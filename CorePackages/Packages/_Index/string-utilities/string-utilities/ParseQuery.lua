local RunService = game:GetService("RunService")
local StringSplit = require(script.Parent.StringSplit)

function assertIsType(value, p, label)
	if RunService:IsStudio() or _G.__TESTEZ_RUNNING_TEST__ then
		assert(
			typeof(value) == p,
			string.format("expects %s to be a %s! it was: %s", label, p, typeof(value))
		)
	end
end

local function urlDecode(text)
	assertIsType(text, "string", "input")
	local text2 = string.gsub(text, "%%(%x%x)", function(p)
		return string.char(tonumber(p, 16))
	end)
	text2 = string.gsub(text2, "+", " ")
	return text2
end

local function ParseQuery(list, callback)
	if list ~= nil then
		assertIsType(list, "string", "input")
	end
	if callback ~= nil then
		assertIsType(callback, "function", "listKeyMapper")
	end

	local isFunction = type(callback) == "function"
	local query = {}
	if list and #list > 0 then
		local stringSplit = StringSplit(list, "[&;]")
		for _, text in ipairs(stringSplit) do
			if text and #text > 0 then
				local v, v2 = unpack(string.split(text, "="))
				if v2 == nil then
					v2 = ""
				end
				v = urlDecode(v)
				v2 = urlDecode(v2)
				if isFunction then
					if query[v] ~= nil then
						local currentValue = callback(v)
						if currentValue == nil then
							currentValue = v
						end
						if type(query[currentValue]) ~= "table" then
							query[currentValue] = { query[v] }
						end
						table.insert(query[currentValue], v2)
						if v ~= currentValue then
							query[v] = v2
						end
					else
						query[v] = v2
					end
				else
					if query[v] == nil then
						query[v] = {}
					end
					table.insert(query[v], v2)
				end
			end
		end
	end
	return query
end

return ParseQuery