package.path = arg[1] .. "/?.lua;" .. package.path
local ok, wildcard = pcall(require, "english_wildcard")
assert(ok, "English wildcard module is not installed")
assert(wildcard.matches("h*o", "hello"), "* must match several letters")
print("PASS: star matches several letters")
assert(wildcard.matches("h?llo", "hello"), "? must match exactly one letter")
print("PASS: question mark matches one letter")
local cases = {
    {"h*ello", "hello", true},
    {"h*l*o", "hello", true},
    {"h**o", "hello", true},
    {"h?l?o", "hello", true},
    {"h???o", "hello", true},
    {"h*?o", "hello", true},
    {"H*O", "hello", true},
    {"h??o", "hello", false},
    {"h???", "hello", false},
    {"h*", "other", false},
    {"hello", "helloworld", false},
    {"caf?", "café", true},
    {"caf??", "café", false},
    {"*", "", true},
    {"?", "", false},
    {"*a*b", "aaab", true},
    {"*a*b", "aaac", false},
    {"*a", "*ba", true},
}
for _, case in ipairs(cases) do
    assert(wildcard.matches(case[1], case[2]) == case[3], case[1] .. " / " .. case[2])
end
local function check_key(input, code, ascii, english, control, expected)
    local ctx = {input = input}
    function ctx:get_option(name)
        if name == "ascii_mode" then return ascii end
        if name == "english" then return english end
    end
    function ctx:push_input(text) self.input = self.input .. text end
    local key = {keycode = code}
    function key:release() return false end
    function key:ctrl() return control end
    function key:alt() return false end
    function key:super() return false end
    assert(wildcard.processor.func(key, {engine = {context = ctx}}) == expected)
end
check_key("hello", 63, false, true, false, 1)
check_key("h*", 111, false, true, false, 1)
check_key("", 63, false, true, false, 2)
check_key("hello", 63, true, true, false, 2)
check_key("hello", 63, false, false, false, 2)
check_key("hello", 63, false, true, true, 2)
check_key("V2", 42, false, true, false, 2)
print("PASS: repeated and mixed wildcards, exact lengths, Unicode and processor guards")
