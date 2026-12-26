local function group(list, p: string) -- 6 equivalent calls inferred from this helper
	return "(" .. p .. (if type(list) == "string" then list else table.concat(list, "|")) .. ")"
end

local function oneOf(list) -- 3 equivalent calls inferred from this helper
	return group(list, "?:") -- inferred equivalent call
end

local function capture(list)
	return group(list, "") -- inferred equivalent call
end

local function zeroOrOneOf(list)
	return oneOf(list) .. "?" -- inferred equivalent call
end

local function lookahead(list)
	return group(list, "?=") -- inferred equivalent call
end

local function negativeLookahead(list)
	return group(list, "?!") -- inferred equivalent call
end

local function lookbehind(list)
	return group(list, "?<=") -- inferred equivalent call
end

local function negativeLookbehind(list)
	return group(list, "?<!") -- inferred equivalent call
end

local function oneOrMore(list)
	return oneOf(list) .. "+" -- inferred equivalent call
end

local function zeroOrMore(list)
	return oneOf(list) .. "*" -- inferred equivalent call
end

local function matchWhole(p: string): string
	return "^" .. p .. "$"
end

local function regexOr(a: string, b: string): string
	return a .. "|" .. b
end

local function set(value: string): string
	return "[" .. value .. "]"
end

local function notSet(value: string): string
	return "[" .. "^" .. value .. "]"
end

return {
	oneOf = oneOf,
	capture = capture,
	zeroOrOneOf = zeroOrOneOf,
	zeroOrMore = zeroOrMore,
	oneOrMore = oneOrMore,
	lookahead = lookahead,
	lookbehind = lookbehind,
	negativeLookahead = negativeLookahead,
	negativeLookbehind = negativeLookbehind,
	matchWhole = matchWhole,
	regexOr = regexOr,
	set = set,
	notSet = notSet,
	SLASH = "\\/",
	QUESTION = "\\?",
	DASH = "\\-",
	DOT = "\\.",
	HASH = "\\#",
	COLON = "\\:",
	STRING_START = "^",
	STRING_END = "$",
	NON_WHITESPACE = "\\S",
	WHITESPACE = "\\s",
	ALPHANUMERIC = "\\w",
}