-- 4 of 4 functions are the same as in GraphQL 15.6.3 (Roblox/graphql-lua, MIT) and take their names from there

local json = {}

local function kind_of(obj): string
	if type(obj) ~= "table" then
		return type(obj)
	end
	local i = 1
	for _ in pairs(obj) do
		if obj[i] ~= nil then
			i += 1
		else
			return "table"
		end
	end
	if i == 1 then
		return "table"
	end
	return "array"
end

local function escape_str(obj: string)
	local in_char = { "\\", '"', "/", "\8", "\f", "\n", "\r", "\t" }
	local out_char = { "\\", '"', "/", "b", "f", "n", "r", "t" }
	for i, c in ipairs(in_char) do
		obj = obj:gsub(c, "\\" .. out_char[i])
	end
	return obj
end

function json.stringify(obj, as_key: boolean?)
	local list = {}
	local kind = kind_of(obj)
	if kind == "array" then
		if as_key then
			error("Can't encode array as key.")
		end
		list[#list + 1] = "["
		for i, val in ipairs(obj) do
			if i > 1 then
				list[#list + 1] = ", "
			end
			list[#list + 1] = json.stringify(val)
		end
		list[#list + 1] = "]"
	elseif kind == "table" then
		if as_key then
			error("Can't encode table as key.")
		end
		list[#list + 1] = "{"
		for k, obj2 in pairs(obj) do
			if #list > 1 then
				list[#list + 1] = ", "
			end
			list[#list + 1] = json.stringify(k, true)
			list[#list + 1] = ":"
			list[#list + 1] = json.stringify(obj2)
		end
		list[#list + 1] = "}"
	elseif kind == "string" then
		return '"' .. escape_str(obj) .. '"'
	elseif kind == "number" then
		if as_key then
			return '"' .. tostring(obj) .. '"'
		end
		return tostring(obj)
	elseif kind == "boolean" then
		return tostring(obj)
	elseif kind == "nil" then
		return "null"
	else
		error("Unjsonifiable type: " .. kind .. ".")
	end
	return table.concat(list)
end

return json