-- 18 of 19 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local LuauPolyfill = require(parent3.LuauPolyfill)
local Number = LuauPolyfill.Number
local String = LuauPolyfill.String
local isNaN = Number.isNaN
local HttpService = game:GetService("HttpService")

local syntaxError = require(parent2.error.syntaxError).syntaxError
local source2 = require(script.Parent.source)

local tokenKind = require(parent.tokenKind)

local ast = require(parent.ast)
local Token = ast.Token
local TokenKind = tokenKind.TokenKind

local toUnicodeString = require(parent2.luaUtils.toUnicodeString)
local dedentBlockStringValue = require(parent.blockString).dedentBlockStringValue

local readBlockString
local readString

local char2hex

local function uniCharCode(a, b, charCodeAt, charCodeAt2): number
	local aHex = char2hex(a)
	local bHex = char2hex(b)
	local cHex = char2hex(charCodeAt)
	local dHex = char2hex(charCodeAt2)

	if aHex < 0 or bHex < 0 or cHex < 0 or dHex < 0 then
		return -1
	end
	return bit32.bor(bit32.lshift(aHex, 12), bit32.lshift(bHex, 8), bit32.lshift(cHex, 4), dHex)
end

function char2hex(charCodeAt)
	if charCodeAt >= 48 and charCodeAt <= 57 then
		return charCodeAt - 48
	elseif charCodeAt >= 65 and charCodeAt <= 70 then
		return charCodeAt - 55
	elseif charCodeAt >= 97 and charCodeAt <= 102 then
		return charCodeAt - 87
	end
	return -1
end

local function readName(source, start: number, line: number, col: number, prev)
	local body = source.body
	local bodyLength = string.len(body)
	local position = start + 1
	local code = 0

	local function firstCondition(): boolean -- 1 equivalent call inferred from this helper
		return position ~= bodyLength + 1
	end
	local function secondCondition(): boolean -- 1 equivalent call inferred from this helper
		code = String.charCodeAt(body, position)
		return not isNaN(code)
	end
	local function thirdConditionFirstPart(): boolean -- 1 equivalent call inferred from this helper
		return code == 95
	end
	local function thirdConditionSecondPart(): boolean -- 1 equivalent call inferred from this helper
		return code >= 48 and code <= 57
	end
	local function thirdConditionThirdPart(): boolean -- 1 equivalent call inferred from this helper
		return code >= 65 and code <= 90
	end
	local function thirdConditionFourthPart(): boolean -- 1 equivalent call inferred from this helper
		return code >= 97 and code <= 122
	end
	local function thirdCondition() -- 1 equivalent call inferred from this helper
		return thirdConditionFirstPart() -- inferred equivalent call
			or thirdConditionSecondPart() -- inferred equivalent call
			or thirdConditionThirdPart() -- inferred equivalent call
			or thirdConditionFourthPart() -- inferred equivalent call
	end

	while firstCondition() and secondCondition() and thirdCondition() do -- inferred equivalent call
		position += 1
	end

	return Token.new(
		TokenKind.NAME,
		start,
		position,
		line,
		col,
		prev,
		String.slice(body, start, position)
	)
end

local function readComment(source, start: number, line: number, col: number, prev)
	local body = source.body

	local position = start

	repeat
		position += 1
		local code = String.charCodeAt(body, position)
	until isNaN(code) or not (code > 31) and code ~= 9

	return Token.new(
		TokenKind.COMMENT,
		start,
		position,
		line,
		col,
		prev,
		String.slice(body, start + 1, position)
	)
end

function printCharCode(code: number)
	if isNaN(code) then
		return TokenKind.EOF
	end

	if code < 127 then
		return HttpService:JSONEncode(string.char(code))
	end

	return toUnicodeString(code)
end

function readDigits(source, start: number, firstCode: number)
	local body = source.body
	local position = start

	if firstCode >= 48 and firstCode <= 57 then
		repeat
			position += 1
			local code = String.charCodeAt(body, position)
		until not (code >= 48 and code <= 57)
		return position
	end
	error(
		syntaxError(
			source,
			position,
			"Invalid number, expected digit but got: " .. printCharCode(firstCode) .. "."
		)
	)
end

function unexpectedCharacterMessage(code: number)
	if code < 32 and code ~= 9 and code ~= 10 and code ~= 13 then
		return "Cannot contain the invalid character " .. printCharCode(code) .. "."
	end

	if code == 39 then
		return "Unexpected single quote character ('), did you mean to use a double quote (\")?"
	end

	return "Cannot parse the unexpected character " .. printCharCode(code) .. "."
end

function isNameStart(code: number): boolean
	local secondCondition = code >= 65 and code <= 90
	local thirdCondition = code >= 97 and code <= 122
	return code == 95 or secondCondition or thirdCondition
end

function readNumber(source, start: number, firstCode: number, line: number, col: number, prev)
	local body = source.body
	local code = firstCode
	local position = start
	local isFloat = false

	if code == 45 then
		position += 1
		code = String.charCodeAt(body, position)
	end
	local code2

	if code == 48 then
		position += 1
		code2 = String.charCodeAt(body, position)
		if code2 >= 48 and code2 <= 57 then
			error(
				syntaxError(
					source,
					position,
					"Invalid number, unexpected digit after 0: " .. printCharCode(code2) .. "."
				)
			)
		end
	else
		position = readDigits(source, position, code)
		code2 = String.charCodeAt(body, position)
	end

	if code2 == 46 then
		isFloat = true

		position += 1
		local code = String.charCodeAt(body, position)
		position = readDigits(source, position, code)

		code2 = String.charCodeAt(body, position)
	end

	if code2 == 69 or code2 == 101 then
		isFloat = true

		position += 1
		local code = String.charCodeAt(body, position)
		if code == 43 or code == 45 then
			position += 1
			code = String.charCodeAt(body, position)
		end
		position = readDigits(source, position, code)
		code2 = String.charCodeAt(body, position)
	end

	if code2 == 46 or isNameStart(code2) then
		error(
			syntaxError(
				source,
				position,
				"Invalid number, expected digit but got: " .. printCharCode(code2) .. "."
			)
		)
	end

	return Token.new(
		isFloat and TokenKind.FLOAT or TokenKind.INT,
		start,
		position,
		line,
		col,
		prev,
		String.slice(body, start, position)
	)
end

local function readToken(lexer, prev)
	local source = lexer.source
	local body = source.body
	local bodyLength = utf8.len(body)

	assert(bodyLength ~= nil, "invalid utf8 supplied for token")

	local pos = prev._end

	while pos <= bodyLength do
		local code = String.charCodeAt(body, pos)

		local line = lexer.line
		local col = pos - lexer.lineStart

		if code == 65279 or code == 9 or code == 32 or code == 44 then
			pos += 1
		elseif code == 10 then
			pos += 1
			lexer.line += 1
			lexer.lineStart = pos - 1
		elseif code == 13 then
			pos = if String.charCodeAt(body, pos + 1) == 10 then pos + 2 else pos + 1

			lexer.line += 1
			lexer.lineStart = pos - 1
		elseif code == 33 then
			return Token.new(TokenKind.BANG, pos, pos + 1, line, col, prev)
		elseif code == 35 then
			return readComment(source, pos, line, col, prev)
		elseif code == 36 then
			return Token.new(TokenKind.DOLLAR, pos, pos + 1, line, col, prev)
		elseif code == 38 then
			return Token.new(TokenKind.AMP, pos, pos + 1, line, col, prev)
		elseif code == 40 then
			return Token.new(TokenKind.PAREN_L, pos, pos + 1, line, col, prev)
		elseif code == 41 then
			return Token.new(TokenKind.PAREN_R, pos, pos + 1, line, col, prev)
		else
			if code == 46 then
				if String.charCodeAt(body, pos + 1) == 46 and String.charCodeAt(body, pos + 2) == 46 then
					return Token.new(TokenKind.SPREAD, pos, pos + 3, line, col, prev)
				end
			elseif code == 58 then
				return Token.new(TokenKind.COLON, pos, pos + 1, line, col, prev)
			elseif code == 61 then
				return Token.new(TokenKind.EQUALS, pos, pos + 1, line, col, prev)
			elseif code == 64 then
				return Token.new(TokenKind.AT, pos, pos + 1, line, col, prev)
			elseif code == 91 then
				return Token.new(TokenKind.BRACKET_L, pos, pos + 1, line, col, prev)
			elseif code == 93 then
				return Token.new(TokenKind.BRACKET_R, pos, pos + 1, line, col, prev)
			elseif code == 123 then
				return Token.new(TokenKind.BRACE_L, pos, pos + 1, line, col, prev)
			elseif code == 124 then
				return Token.new(TokenKind.PIPE, pos, pos + 1, line, col, prev)
			elseif code == 125 then
				return Token.new(TokenKind.BRACE_R, pos, pos + 1, line, col, prev)
			elseif code == 34 then
				if String.charCodeAt(body, pos + 1) == 34 and String.charCodeAt(body, pos + 2) == 34 then
					return readBlockString(source, pos, line, col, prev, lexer)
				end
				return readString(source, pos, line, col, prev)
			elseif
				code == 45
				or code == 48
				or code == 49
				or code == 50
				or code == 51
				or code == 52
				or code == 53
				or code == 54
				or code == 55
				or code == 56
				or code == 57
			then
				return readNumber(source, pos, code, line, col, prev)
			elseif
				code == 65
				or code == 66
				or code == 67
				or code == 68
				or code == 69
				or code == 70
				or code == 71
				or code == 72
				or code == 73
				or code == 74
				or code == 75
				or code == 76
				or code == 77
				or code == 78
				or code == 79
				or code == 80
				or code == 81
				or code == 82
				or code == 83
				or code == 84
				or code == 85
				or code == 86
				or code == 87
				or code == 88
				or code == 89
				or code == 90
				or code == 95
				or code == 97
				or code == 98
				or code == 99
				or code == 100
				or code == 101
				or code == 102
				or code == 103
				or code == 104
				or code == 105
				or code == 106
				or code == 107
				or code == 108
				or code == 109
				or code == 110
				or code == 111
				or code == 112
				or code == 113
				or code == 114
				or code == 115
				or code == 116
				or code == 117
				or code == 118
				or code == 119
				or code == 120
				or code == 121
				or code == 122
			then
				return readName(source, pos, line, col, prev)
			end
			error(syntaxError(source, pos, unexpectedCharacterMessage(code)))
		end
	end
	local line = lexer.line
	local col = pos - lexer.lineStart
	return Token.new(TokenKind.EOF, bodyLength + 1, bodyLength + 1, line, col, prev)
end

local Lexer = {}
Lexer.__index = Lexer

function Lexer.new(source)
	local startOfFileToken = Token.new(TokenKind.SOF, 1, 1, 0, 0, nil)

	local self = {}
	self.source = source
	self.lastToken = startOfFileToken
	self.token = startOfFileToken
	self.line = 1
	self.lineStart = 0

	return setmetatable(self, Lexer)
end

function Lexer:advance()
	self.lastToken = self.token
	self.token = self:lookahead()
	return self.token
end

function Lexer:lookahead()
	local token = self.token
	if token.kind ~= TokenKind.EOF then
		repeat
			if token.next then
				token = token.next
			else
				local nextToken = readToken(self, token)
				token.next = nextToken
				nextToken.prev = token
				token = nextToken
			end
		until token.kind ~= TokenKind.COMMENT
	end
	return token
end

local function isPunctuatorTokenKind(kind): boolean
	return kind == TokenKind.BANG
		or kind == TokenKind.DOLLAR
		or kind == TokenKind.AMP
		or kind == TokenKind.PAREN_L
		or kind == TokenKind.PAREN_R
		or kind == TokenKind.SPREAD
		or kind == TokenKind.COLON
		or kind == TokenKind.EQUALS
		or kind == TokenKind.AT
		or kind == TokenKind.BRACKET_L
		or kind == TokenKind.BRACKET_R
		or kind == TokenKind.BRACE_L
		or kind == TokenKind.PIPE
		or kind == TokenKind.BRACE_R
end

function readBlockString(source, start, line, col, prev, lexer)
	local body = source.body
	local position = start + 3
	local chunkStart = position

	local rawValue = ""

	while position <= string.len(body) and not isNaN(String.charCodeAt(body, position)) do
		local code = String.charCodeAt(body, position)

		if
			code == 34
			and String.charCodeAt(body, position + 1) == 34
			and String.charCodeAt(body, position + 2) == 34
		then
			local rawValue = rawValue .. String.slice(body, chunkStart, position)
			return Token.new(
				TokenKind.BLOCK_STRING,
				start,
				position + 3,
				line,
				col,
				prev,
				dedentBlockStringValue(rawValue)
			)
		end

		if code < 32 and code ~= 9 and code ~= 10 and code ~= 13 then
			error(
				syntaxError(
					source,
					position,
					"Invalid character within String: " .. printCharCode(code) .. "."
				)
			)
		end

		if code == 10 then
			position += 1
			lexer.line += 1
			lexer.lineStart = position - 1
		elseif code == 13 then
			if String.charCodeAt(body, position + 1) == 10 then
				position += 2
			else
				position += 1
			end

			lexer.line += 1
			lexer.lineStart = position - 1
		elseif
			code == 92
			and String.charCodeAt(body, position + 1) == 34
			and String.charCodeAt(body, position + 2) == 34
			and String.charCodeAt(body, position + 3) == 34
		then
			rawValue ..= String.slice(body, chunkStart, position) .. '"""'
			position += 4
			chunkStart = position
		else
			position += 1
		end
	end

	error(syntaxError(source, position, "Unterminated string."))
end

function readString(source, start, line, col, prev)
	local body = source.body
	local bodyLength = utf8.len(body)
	assert(bodyLength ~= nil, "invalid utf8 sequence detected")
	local position = start + 1
	local chunkStart = position
	local value = ""

	while position <= bodyLength do
		local code = String.charCodeAt(body, position)

		if isNaN(code) then
			break
		end

		if code == 34 then
			local value = value .. String.slice(body, chunkStart, position)
			return Token.new(TokenKind.STRING, start, position + 1, line, col, prev, value)
		end

		if code == 10 or code == 13 then
			break
		end

		if code < 32 and code ~= 9 then
			error(
				syntaxError(
					source,
					position,
					"Invalid character within String: " .. printCharCode(code) .. "."
				)
			)
		end

		position += 1
		if code == 92 then
			value ..= String.slice(body, chunkStart, position - 1)
			local code = String.charCodeAt(body, position)
			if code == 34 then
				value ..= '"'
			elseif code == 47 then
				value ..= "/"
			elseif code == 92 then
				value ..= "\\"
			elseif code == 98 then
				value ..= "\8"
			elseif code == 102 then
				value ..= "\f"
			elseif code == 110 then
				value ..= "\n"
			elseif code == 114 then
				value ..= "\r"
			elseif code == 116 then
				value ..= "\t"
			elseif code == 117 then
				local charCode = uniCharCode(
					String.charCodeAt(body, position + 1),
					String.charCodeAt(body, position + 2),
					String.charCodeAt(body, position + 3),
					String.charCodeAt(body, position + 4)
				)
				if charCode < 0 then
					local invalidSequence = String.slice(body, position + 1, position + 5)
					error(
						syntaxError(
							source,
							position,
							"Invalid character escape sequence: \\u" .. invalidSequence .. "."
						)
					)
				end
				value ..= utf8.char(charCode)
				position += 4
			else
				error(
					syntaxError(
						source,
						position,
						"Invalid character escape sequence: \\" .. utf8.char(code) .. "."
					)
				)
			end

			position += 1
			chunkStart = position
		end
	end

	error(syntaxError(source, position, "Unterminated string."))
end

return {
	Lexer = Lexer,
	isPunctuatorTokenKind = isPunctuatorTokenKind,
}