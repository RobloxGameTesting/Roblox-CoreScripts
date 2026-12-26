local InlineRichText = script:FindFirstAncestor("InlineRichText")
local parent = InlineRichText.Parent

local result = require(InlineRichText.Logger):new(script.Name)

local Cryo = require(parent.Cryo)

local dict = {}

local function getMemoKey(a: string, b: string): string -- 2 equivalent calls inferred from this helper
	return `${a}___${b}`
end

local function getMemo(key: string, key2: string, key3: string) -- 1 equivalent call inferred from this helper
	local memoKey = getMemoKey(key2, key3) -- inferred equivalent call
	return dict[key][memoKey]
end

local function setMemo(key: string, key2: string, key3: string, found: boolean) -- 3 equivalent calls inferred from this helper
	local memoKey = getMemoKey(key2, key3) -- inferred equivalent call
	dict[key][memoKey] = found
end

local function isDescendant(dict2, key: string, p: string, key2: string)
	if not dict[key] then
		dict[key] = {}
	end

	local set = {}
	local function dfs(key3: string)
		set[key3] = true
		local memo = getMemo(key, key3, key2) -- inferred equivalent call
		if memo ~= nil then
			return memo
		end
		local entry = dict2[key3]
		if not entry then
			result:error(`Node {key3} not found in graph`)
			setMemo(key, key3, key2, false) -- inferred equivalent call
			return false
		end

		if entry.children[key2] then
			setMemo(key, key3, key2, true) -- inferred equivalent call
			return true
		end

		local filtered = Cryo.List.filter(Cryo.Dictionary.keys(entry.children), function(key): boolean
			if not set[key] and entry.children[key] then
				return true
			end
			return false
		end)
		local found = false
		for _, v in filtered do
			if dfs(v) then
				found = true
				break
			end
		end
		setMemo(key, key3, key2, found) -- inferred equivalent call
		return found
	end
	return dfs(p)
end

return isDescendant