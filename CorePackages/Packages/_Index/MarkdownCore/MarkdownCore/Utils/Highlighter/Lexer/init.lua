local Lexer = {}

local Language = require(script.Language)
local keyword = Language.keyword
local builtin = Language.builtin
local libraries = Language.libraries

Lexer.language = Language

local list = {
	{ "^[%c%s]*[%a_][%w_]*[%c%s]*", "var" },

	{ "^[%c%s]*0[xX][%da-fA-F_]+[%c%s]*", "number" },
	{ "^[%c%s]*0[bB][01_]+[%c%s]*", "number" },
	{ "^[%c%s]*%d+%.?%d*[eE][%+%-]?%d+[%c%s]*", "number" },
	{ "^[%c%s]*%d+[%._]?[%d_eE]*[%c%s]*", "number" },

	{ "^[%c%s]*(['\"])%1[%c%s]*", "string" },
	{ "^[%c%s]*(['\"])[^\n]-([^\\]%1)[%c%s]*", "string" },
	{ "^[%c%s]*(['\"]).-\n[%c%s]*", "string" },
	{ "^[%c%s]*(['\"])[^\n]*[%c%s]*", "string" },
	{ "^[%c%s]*%[(=*)%[.-%]%1%][%c%s]*", "string" },
	{ "^[%c%s]*%[=*%[.-.*[%c%s]*", "string" },
	{ "^[%c%s]*`[^\n]-`[%c%s]*", "string_inter" },

	{ "^[%c%s]*%-%-%[(=*)%[.-%]%1%][%c%s]*", "comment" },
	{ "^[%c%s]*%-%-%[=*%[.-.*[%c%s]*", "comment" },
	{ "^[%c%s]*%-%-.-\n[%c%s]*", "comment" },
	{ "^[%c%s]*%-%-.*[%c%s]*", "comment" },

	{ "^[%c%s]*[:;<>/~%*%(%)%-={},%.#%^%+%%]+[%c%s]*", "operator" },
	{ "^[%c%s]*[%[%]]+[%c%s]*", "operator" },

	{ "^[%c%s]*[%z\1-\127\194-\244][\128-\191]+[%c%s]*", "iden" },

	{ "^.", "iden" },
}

local patterns = {}
local kinds = {}
for k, item in list do
	patterns[k] = item[1]
	kinds[k] = item[2]
end

function Lexer.scan(source: string)
	local v = 1
	local len = #source
	local foundText = ""
	local text = ""
	local text2 = ""
	local v2 = ""

	local thread = coroutine.create(function()
		while v <= len do
			local flag = false
			for i, pattern in ipairs(patterns) do
				local start, finish = string.find(source, pattern, v)
				if start ~= nil then
					v = finish + 1
					flag = true

					local text3 = string.sub(source, start, finish)
					local kind = kinds[i]
					local currentKind = kind

					if kind == "var" then
						local text4 = string.gsub(text3, "[%c%s]+", "")

						if keyword[text4] then
							currentKind = "keyword"
						elseif builtin[text4] then
							currentKind = "builtin"
						elseif string.find(foundText, "%.[%s%c]*$") and v2 ~= "comment" then
							local text5 = string.gsub(text, "[%c%s]+", "")
							local library = libraries[text5]
							if library and library[text4] and not string.find(text2, "%.[%s%c]*$") then
								currentKind = "builtin"
							else
								currentKind = "iden"
							end
						else
							currentKind = "iden"
						end
					elseif kind == "string_inter" then
						if not string.find(text3, "[^\\]{") then
							currentKind = "string"
						else
							currentKind = nil

							local flag2 = true
							local v3 = 1
							local len2 = #text3
							while v3 <= len2 do
								local start2, finish2 = string.find(text3, "^.-[^\\][{}]", v3)
								if start2 == nil then
									coroutine.yield("string", string.sub(text3, v3))
									break
								end

								if flag2 then
									v3 = finish2 + 1
									coroutine.yield("string", string.sub(text3, start2, finish2))

									flag2 = false
								else
									v3 = finish2
									local text4 = string.sub(text3, start2, finish2 - 1)
									for k, v4 in Lexer.scan(text4) do
										coroutine.yield(k, v4)
									end

									flag2 = true
								end
							end
						end
					end

					text2 = text
					text = foundText
					foundText = text3
					v2 = currentKind or kind
					if not currentKind then
						break
					end
					coroutine.yield(currentKind, text3)
					break
				end
			end

			if not flag then
				return
			end
		end
	end)

	return function()
		if coroutine.status(thread) == "dead" then
			return
		end

		local success, result, v = coroutine.resume(thread)
		if success and result then
			return result, v
		end
	end
end

function Lexer.navigator()
	local v = {
		Source = "",
		TokenCache = table.create(50),
		_RealIndex = 0,
		_UserIndex = 0,
		_ScanThread = nil,
	}

	function v:Destroy()
		self.Source = nil
		self._RealIndex = nil
		self._UserIndex = nil
		self.TokenCache = nil
		self._ScanThread = nil
	end

	function v:SetSource(source)
		self.Source = source

		self._RealIndex = 0
		self._UserIndex = 0
		table.clear(self.TokenCache)

		self._ScanThread = coroutine.create(function()
			for k, v in Lexer.scan(self.Source) do
				self._RealIndex += 1
				self.TokenCache[self._RealIndex] = { k, v }
				coroutine.yield(k, v)
			end
		end)
	end

	function v.Next()
		v._UserIndex += 1

		if v._RealIndex >= v._UserIndex then
			return table.unpack(v.TokenCache[v._UserIndex])
		end
		if coroutine.status(v._ScanThread) == "dead" then
			return
		end
		local success, result, v2 = coroutine.resume(v._ScanThread)
		if success and result then
			return result, v2
		end
	end

	function v.Peek(x)
		local sum = v._UserIndex + x

		if sum <= v._RealIndex then
			if sum > 0 then
				return table.unpack(v.TokenCache[sum])
			end

			return
		end

		if coroutine.status(v._ScanThread) == "dead" then
			return
		end
		local count = sum - v._RealIndex

		local result, v2
		for _ = 1, count do
			local success
			success, result, v2 = coroutine.resume(v._ScanThread)
			if not success and not result then
				break
			end
		end

		return result, v2
	end

	return v
end

return Lexer