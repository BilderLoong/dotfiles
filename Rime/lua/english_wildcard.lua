local M = {}

-- Private cursors avoid exponential backtracking with repeated stars.
function M.matches(pattern, text)
    local needle, word = pattern:lower(), text:lower()
    local p, t, star, retry = 1, 1, nil, nil
    while t <= #word do
        local token = needle:sub(p, p)
        if token == "*" then
            star, retry, p = p, t, p + 1
        elseif token == "?" or (token ~= "" and token == word:sub(t, t)) then
            p, t = p + 1, (utf8.offset(word, 2, t) or (#word + 1))
        elseif star then
            retry = utf8.offset(word, 2, retry) or (#word + 1)
            t, p = retry, star + 1
        else
            return false
        end
    end
    return needle:sub(p):match("^%**$") ~= nil
end

local function is_wildcard(input)
    -- Uppercase V stays reserved for the existing calculator.
    return input:match("^[A-UW-Za-z][A-Za-z]*[*?][A-Za-z*?]*$") ~= nil
end

local P = {}
function P.func(key, env)
    local ctx = env.engine.context
    if key:release() or key:ctrl() or key:alt() or key:super()
        or ctx:get_option("ascii_mode") or not ctx:get_option("english") then
        return 2
    end
    local input = ctx.input
    local code = key.keycode
    local wildcard_key = code == 42 or code == 63
    local letter_key = (code >= 65 and code <= 90) or (code >= 97 and code <= 122)
    local can_start = input:match("^[A-UW-Za-z][A-Za-z]*$") ~= nil
    if (wildcard_key and (can_start or is_wildcard(input)))
        or (letter_key and is_wildcard(input)) then
        ctx:push_input(string.char(code))
        return 1
    end
    return 2
end

-- Read the public English word list only when a wildcard query first needs it.
local function read_dictionary(path)
    local file, err = io.open(path, "r")
    if not file then return nil, err end
    local buckets = {}
    for line in file:lines() do
        if line:sub(1, 1) ~= "#" then
            local word, _, weight = line:match("^([^\t]+)\t([^\t]+)\t?(.*)$")
            if word then
                local first = word:sub(1, 1):lower()
                buckets[first] = buckets[first] or {}
                table.insert(buckets[first], {word = word, lower = word:lower(), weight = tonumber(weight) or 0})
            end
        end
    end
    file:close()
    return buckets
end

local function find_words(entries, pattern)
    local prefix = pattern:match("^([a-z]+)")
    local results = {}
    for _, entry in ipairs(entries) do
        if entry.lower:sub(1, #prefix) == prefix and M.matches(pattern, entry.lower) then
            table.insert(results, entry)
        end
    end
    -- table.sort requires private mutation. The source records stay unchanged.
    table.sort(results, function(a, b)
        if a.weight ~= b.weight then return a.weight > b.weight end
        return a.word < b.word
    end)
    return results
end

local T = {}
function T.init(env)
    env.dictionary_path = rime_api.get_user_data_dir() .. "/dicts/en.dict.yaml"
end

function T.func(input, seg, env)
    local ctx = env.engine.context
    if ctx:get_option("ascii_mode") or not ctx:get_option("english")
        or not seg:has_tag("english_wildcard") or not is_wildcard(input) then
        return
    end
    ctx.composition:back().prompt = "〔英文通配〕"
    if not env.buckets then
        env.buckets, env.load_error = read_dictionary(env.dictionary_path)
    end
    if not env.buckets then
        ctx.composition:back().prompt = "〔英文词库读取失败〕"
        return
    end
    local pattern = input:lower()
    local start_pos, end_pos = seg.start, seg._end
    if env.last_pattern ~= pattern then
        env.last_results = find_words(env.buckets[pattern:sub(1, 1)] or {}, pattern)
        env.last_pattern = pattern
    end
    for index = 1, #env.last_results do
        local entry = env.last_results[index]
        local cand = Candidate("english_wildcard", start_pos, end_pos, entry.word, "")
        cand.quality = 1000
        yield(cand)
    end
end

M.processor = P
M.translator = T
return M
