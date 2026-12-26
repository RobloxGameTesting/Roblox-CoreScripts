-- 19 of 19 functions are the same as in RoactNavigation 0.5.10 (Roblox/roact-navigation, MIT) and take their names from there

local root = script.Parent.Parent
local Packages = root.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local RegExp = require(Packages.RegExp)

local function TypeError(message)
	return message
end

local exports = {}

local escapeString
local flags

local function lexer(str: string)
	local tokens = {}
	local index = 1

	local function preIncrement_i(p) -- 6 equivalent calls inferred from this helper
		index += 1
		return p
	end

	local function getChar(i): string -- 14 equivalent calls inferred from this helper
		return string.sub(str, i, i)
	end

	local strLength = string.len(str)

	while index <= strLength do
		local char = string.sub(str, index, index)

		if char == "*" or char == "+" or char == "?" then
			local token = { type = "MODIFIER", index = 0, value = 0 }

			token.index = index
			local value = index
			preIncrement_i() -- inferred equivalent call
			token.value = getChar(value) -- inferred equivalent call
			table.insert(tokens, token)
		elseif char == "\\" then
			local value = index
			preIncrement_i() -- inferred equivalent call
			local value2 = index
			preIncrement_i() -- inferred equivalent call
			table.insert(tokens, {
				type = "ESCAPED_CHAR",
				index = value,
				value = getChar(value2), -- inferred equivalent call
			})
		elseif char == "{" then
			local token = { type = "OPEN", index = 0, value = 0 }

			token.index = index
			local value = index
			preIncrement_i() -- inferred equivalent call
			token.value = getChar(value) -- inferred equivalent call
			table.insert(tokens, token)
		elseif char == "}" then
			local token = { type = "CLOSE", index = 0, value = 0 }

			token.index = index
			local value = index
			preIncrement_i() -- inferred equivalent call
			token.value = getChar(value) -- inferred equivalent call
			table.insert(tokens, token)
		elseif char == ":" then
			local name = ""
			local j = index + 1

			local function preIncrement_j(p) -- 1 equivalent call inferred from this helper
				j += 1
				return p
			end

			while j <= strLength do
				local code = string.byte(str, j)

				if
					not (code >= 48 and code <= 57)
					and not (code >= 65 and code <= 90)
					and not (code >= 97 and code <= 122)
					and code ~= 95
				then
					break
				end

				local value = j
				preIncrement_j() -- inferred equivalent call
				name ..= getChar(value) -- inferred equivalent call
			end

			if name == "" then
				error(("Missing parameter name at %d"):format(index))
			end

			table.insert(tokens, {
				type = "NAME",
				index = index,
				value = name,
			})
			index = j
		elseif char == "(" then
			local count = 1
			local pattern = ""
			local j = index + 1
			if getChar(j) == "?" then -- inferred equivalent call
				error(('Pattern cannot start with "?" at %d'):format(j))
			end

			local function preIncrement_j(p) -- 3 equivalent calls inferred from this helper
				j += 1
				return p
			end

			while j <= strLength do
				if getChar(j) == "\\" then -- inferred equivalent call
					local value = j
					preIncrement_j() -- inferred equivalent call
					local char2 = getChar(value) -- inferred equivalent call
					local value = j
					preIncrement_j() -- inferred equivalent call
					pattern ..= char2 .. getChar(value) -- inferred equivalent call
				end

				if getChar(j) == ")" then -- inferred equivalent call
					count -= 1
					if count == 0 then
						j += 1
						break
					end
				elseif getChar(j) == "(" then -- inferred equivalent call
					count += 1

					if getChar(j + 1) ~= "?" then -- inferred equivalent call
						error(("Capturing groups are not allowed at %d"):format(j))
					end
				end

				local value = j
				preIncrement_j() -- inferred equivalent call
				pattern ..= getChar(value) -- inferred equivalent call
			end

			if count ~= 0 then
				error(("Unbalanced pattern at %d"):format(index))
			end
			if pattern == "" then
				error(("Missing pattern at %d"):format(index))
			end

			table.insert(tokens, {
				type = "PATTERN",
				index = index,
				value = pattern,
			})
			index = j
		else
			local token = { type = "CHAR", index = 0, value = 0 }

			token.index = index
			local value = index
			preIncrement_i() -- inferred equivalent call
			token.value = getChar(value) -- inferred equivalent call
			table.insert(tokens, token)
		end
	end

	table.insert(tokens, {
		type = "END",
		index = index,
		value = "",
	})

	return tokens
end

function exports.parse(str: string, optionalOptions)
	local options = optionalOptions or {}
	local tokens = lexer(str)

	local prefixes = "./"
	if options.prefixes ~= nil and options.prefixes ~= "" then
		prefixes = options.prefixes
	end
	local defaultPattern = string.format("[^%s]+?", escapeString(options.delimiter or "/#?"))
	local result = {}
	local key = 0
	local i = 1
	local path = ""

	local function preIncrement_i(p) -- 1 equivalent call inferred from this helper
		i += 1
		return p
	end

	local function preIncrement_key(p) -- 2 equivalent calls inferred from this helper
		key += 1
		return p
	end

	local function tryConsume(type_) -- 14 equivalent calls inferred from this helper
		if i <= #tokens and tokens[i].type == type_ then
			local value = i
			preIncrement_i() -- inferred equivalent call
			return tokens[value].value
		end

		return nil
	end

	local function mustConsume(type_)
		local value = tryConsume(type_) -- inferred equivalent call
		if value ~= nil then
			return value
		end
		local token = tokens[i]
		if token == nil then
			error(("Expected token %s, got nil"):format(type_))
		end
		local nextType = token.type
		local index = token.index
		error(("Unexpected %s at %d, expected %s"):format(nextType, index, type_))
	end

	local function consumeText()
		local result = ""
		local value = tryConsume("CHAR") or tryConsume("ESCAPED_CHAR") -- inferred equivalent call
		while value and value ~= "" do
			result ..= value

			value = tryConsume("CHAR") or tryConsume("ESCAPED_CHAR") -- inferred equivalent call
		end
		return result
	end

	while #tokens >= i do
		local char = tryConsume("CHAR") -- inferred equivalent call
		local name = tryConsume("NAME") -- inferred equivalent call
		local pattern = tryConsume("PATTERN") -- inferred equivalent call
		if name and name ~= "" or pattern and pattern ~= "" then
			local prefix = char or ""

			if string.find(prefixes, prefix) == nil then
				path ..= prefix
				prefix = ""
			end

			if path ~= nil and path ~= "" then
				table.insert(result, path)
				path = ""
			end

			local resultName = name
			if name == nil or name == "" then
				resultName = key
				preIncrement_key() -- inferred equivalent call
			end
			local resultPattern = pattern
			if pattern == nil or pattern == "" then
				resultPattern = defaultPattern
			end

			table.insert(result, {
				name = resultName,
				prefix = prefix,
				suffix = "",
				pattern = resultPattern,
				modifier = tryConsume("MODIFIER") or "", -- inferred equivalent call
			})
		else
			local value = char or tryConsume("ESCAPED_CHAR") -- inferred equivalent call
			if value and value ~= "" then
				path ..= value
			else
				if path and path ~= "" then
					table.insert(result, path)
					path = ""
				end
				local open = tryConsume("OPEN") -- inferred equivalent call
				if open and open ~= "" then
					local prefix = consumeText()
					local name = tryConsume("NAME") or "" -- inferred equivalent call
					local pattern = tryConsume("PATTERN") or "" -- inferred equivalent call
					local suffix = consumeText()

					mustConsume("CLOSE")

					if name == "" and pattern ~= "" then
						name = key
						preIncrement_key() -- inferred equivalent call
					end

					if name ~= "" and name ~= 0 and (pattern == nil or pattern == "") then
						pattern = defaultPattern
					end

					table.insert(result, {
						name = name,
						pattern = pattern,
						prefix = prefix,
						suffix = suffix,
						modifier = tryConsume("MODIFIER") or "", -- inferred equivalent call
					})
				else
					mustConsume("END")
				end
			end
		end
	end

	return result
end

function exports.compile(str: string, options)
	return exports.tokensToFunction(exports.parse(str, options), options)
end

function exports.tokensToFunction(tokens, optionalOptions)
	if optionalOptions == nil then
		optionalOptions = {}
	end

	local reFlags = flags(optionalOptions)
	local encode = optionalOptions.encode or function(p: string): string
		return p
	end
	local validate = optionalOptions.validate
	if validate == nil then
		validate = true
	end

	local matches = Array.map(tokens, function(token)
		if type(token) == "table" then
			return RegExp(("^(?:%s)$"):format(token.pattern), reFlags)
		end
		return nil
	end)

	return function(data)
		local path = ""

		for i, token in tokens do
			if type(token) == "string" then
				path ..= token
			else
				local value = if data then data[tostring(token.name)] else nil
				local optional = token.modifier == "?" or token.modifier == "*"
				local repeat_ = token.modifier == "*" or token.modifier == "+"

				if Array.isArray(value) then
					if not repeat_ then
						error(('Expected "%s" to not repeat, but got an array'):format(token.name))
					end

					if #value == 0 then
						if optional then
							continue
						end

						error(('Expected "%s" to not be empty'):format(token.name))
					end

					for _, element in value do
						local segment = encode(element, token)

						if validate and not matches[i]:test(segment) then
							error(
								('Expected all "%s" to match "%s", but got "%s"'):format(
									token.name,
									token.pattern,
									segment
								)
							)
						end

						path ..= token.prefix .. segment .. token.suffix
					end
				else
					local valueType = type(value)
					if valueType == "string" or valueType == "number" then
						local segment = encode(tostring(value), token)

						if validate and not matches[i]:test(segment) then
							error(
								('Expected "%s" to match "%s", but got "%s"'):format(token.name, token.pattern, segment)
							)
						end

						path ..= token.prefix .. segment .. token.suffix
					elseif not optional then
						local typeOfMessage = repeat_ and "an array" or "a string"
						error(('Expected "%s" to be %s'):format(tostring(token.name), typeOfMessage))
					end
				end
			end
		end

		return path
	end
end

function exports.match(str, options)
	local keys = {}
	local re = exports.pathToRegexp(str, keys, options)
	return exports.regexpToFunction(re, keys, options)
end

function exports.regexpToFunction(re, keys, options)
	if options == nil then
		options = {}
	end
	local decode = options.decode or function(p: string): string
		return p
	end

	return function(pathname: string)
		local matches = re:exec(pathname)
		if not matches then
			return false
		end

		local path = matches[1]
		local index = matches.index or 0
		local params = {}

		for i = 2, matches.n do
			if matches[i] == nil then
				continue
			end

			local key = keys[i - 1]
			if key.modifier == "*" or key.modifier == "+" then
				params[key.name] = Array.map(string.split(matches[i], key.prefix .. key.suffix), function(p)
					return decode(p, key)
				end)
			else
				params[key.name] = decode(matches[i], key)
			end
		end

		return {
			path = path,
			index = index,
			params = params,
		}
	end
end

function escapeString(text: string)
	return string.gsub(text, "[%.%+%*%?=%^!:${}%(%)%[%]|/\\]", function(p)
		return "\\" .. p
	end)
end

function flags(options): string
	if options and options.sensitive then
		return ""
	end
	return "i"
end

local function arrayToRegexp(paths, keys, options)
	local parts = Array.map(paths, function(path)
		return exports.pathToRegexp(path, keys, options).source
	end)

	return RegExp(("(?:%s)"):format(table.concat(parts, "|")), flags(options))
end

local function stringToRegexp(path, keys, options)
	return exports.tokensToRegexp(exports.parse(path, options), keys, options)
end

function exports.tokensToRegexp(tokens, keys, optionalOptions)
	local options = {}
	if optionalOptions ~= nil then
		options = optionalOptions
	end
	local strict = options.strict
	if strict == nil then
		strict = false
	end
	local start = options.start
	if start == nil then
		start = true
	end
	local end_ = options.end_
	if end_ == nil then
		end_ = true
	end
	local encode = options.encode or function(p: string): string
		return p
	end

	local endsWith = if options.endsWith then ("[%s]|$"):format(escapeString(options.endsWith or "")) else "$"
	local delimiter = ("[%s]"):format(escapeString(options.delimiter or "/#?"))
	local route = start and "^" or ""

	for _, token in tokens do
		if type(token) == "string" then
			route ..= escapeString(encode(token))
		else
			local prefix = escapeString(encode(token.prefix))
			local suffix = escapeString(encode(token.suffix))

			if token.pattern and token.pattern ~= "" then
				if keys then
					table.insert(keys, token)
				end

				if prefix and prefix ~= "" or suffix and suffix ~= "" then
					if token.modifier == "+" or token.modifier == "*" then
						local mod = token.modifier == "*" and "?" or ""
						route ..= ("(?:%s((?:%s)(?:%s%s(?:%s))*)%s)%s"):format(
							prefix,
							token.pattern,
							suffix,
							prefix,
							token.pattern,
							suffix,
							mod
						)
					else
						route ..= ("(?:%s(%s)%s)%s"):format(prefix, token.pattern, suffix, token.modifier)
					end
				else
					route ..= ("(%s)%s"):format(token.pattern, token.modifier)
				end
			else
				route ..= ("(?:%s%s)%s"):format(prefix, suffix, token.modifier)
			end
		end
	end

	if end_ then
		if not strict then
			route ..= ("%s?"):format(delimiter)
		end

		if options.endsWith and options.endsWith ~= "" then
			route ..= ("(?=%s)"):format(endsWith)
		else
			route ..= "$"
		end
	else
		local endToken = tokens[#tokens]
		local isEndDelimited = endToken == nil
		if type(endToken) == "string" then
			isEndDelimited = string.find(delimiter, endToken:sub(-1)) ~= nil
		end

		if not strict then
			route ..= string.format("(?:%s(?=%s))?", delimiter, endsWith)
		end
		if not isEndDelimited then
			route ..= string.format("(?=%s|%s)", delimiter, endsWith)
		end
	end

	return RegExp(route, flags(options))
end

function exports.pathToRegexp(path, keys, options)
	if Array.isArray(path) then
		return arrayToRegexp(path, keys, options)
	end
	return stringToRegexp(path, keys, options)
end

return exports