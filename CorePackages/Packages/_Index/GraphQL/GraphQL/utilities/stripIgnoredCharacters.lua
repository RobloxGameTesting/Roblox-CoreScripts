-- 2 of 3 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there; others: the main chunk

local parent = script.Parent.Parent
local language = parent.language
local parent2 = parent.Parent
local String = require(parent2.LuauPolyfill).String

local languageSource = require(language.source)
local Source = languageSource.Source

local isSource = languageSource.isSource
local TokenKind = require(language.tokenKind).TokenKind
local languageLexer = require(language.lexer)
local Lexer = languageLexer.Lexer
local isPunctuatorTokenKind = languageLexer.isPunctuatorTokenKind
local blockString = require(language.blockString)
local dedentBlockStringValue = blockString.dedentBlockStringValue
local getBlockStringIndentation = blockString.getBlockStringIndentation

local dedentBlockString

local function stripIgnoredCharacters(source)
	local sourceObj = if isSource(source) then source else Source.new(source)

	local body = sourceObj.body
	local lexer = Lexer.new(sourceObj)
	local strippedBody = ""

	local wasLastAddedTokenNonPunctuator = false
	while lexer:advance().kind ~= TokenKind.EOF do
		local currentToken = lexer.token
		local tokenKind = currentToken.kind

		local isNonPunctuator = not isPunctuatorTokenKind(currentToken.kind)
		if wasLastAddedTokenNonPunctuator and (isNonPunctuator or currentToken.kind == TokenKind.SPREAD) then
			strippedBody ..= " "
		end

		local tokenBody = String.slice(body, currentToken.start, currentToken._end)
		if tokenKind == TokenKind.BLOCK_STRING then
			strippedBody ..= dedentBlockString(tokenBody)
		else
			strippedBody ..= tokenBody
		end

		wasLastAddedTokenNonPunctuator = isNonPunctuator
	end

	return strippedBody
end

function dedentBlockString(blockStr: string)
	local rawStr = String.slice(blockStr, 4, -3)
	local body = dedentBlockStringValue(rawStr)

	if getBlockStringIndentation(body) > 0 then
		body = "\n" .. body
	end

	local bodyLength = utf8.len(body)
	assert(bodyLength ~= nil, "invalid utf8 detected: " .. body)
	local lastChar = String.slice(body, bodyLength)
	local hasTrailingQuote = lastChar == '"' and String.slice(body, -4) ~= '\\"""'
	if hasTrailingQuote or lastChar == "\\" then
		body ..= "\n"
	end

	return '"""' .. body .. '"""'
end

return { stripIgnoredCharacters = stripIgnoredCharacters }