local SduiSharedUtilities = script:FindFirstAncestor("SduiSharedUtilities")

local parent = SduiSharedUtilities.Parent
local FFlagLuaAppEnableSduiHomePage = require(parent.SharedFlags).FFlagLuaAppEnableSduiHomePage

local SduiIntegrationTypes = require(SduiSharedUtilities.SduiIntegrationTypes)

local SduiInputDataMerge = {}

local function isArrayLike(list): boolean -- 2 equivalent calls inferred from this helper
	return typeof(list) == "table" and #list > 0
end

local function shallowAssignFromNew(dict, items) -- 2 equivalent calls inferred from this helper
	for k, item in items do
		dict[k] = item
	end
end

local function appendArray(list, items) -- 2 equivalent calls inferred from this helper
	for _, item in items do
		table.insert(list, item)
	end
end

local function mergeInto(dict, items, callback, list)
	for k, item in items do
		if typeof(item) == "table" then
			table.insert(list, tostring(k))

			local kind = if callback then callback(list, item, dict[k]) else nil

			if not FFlagLuaAppEnableSduiHomePage or kind ~= "preserve" then
				if kind == "replace" then
					dict[k] = item
				elseif kind == "merge" then
					if dict[k] == nil then
						dict[k] = item
					else
						shallowAssignFromNew(dict[k], item) -- inferred equivalent call
					end
				elseif kind == "append" then
					if dict[k] == nil then
						dict[k] = item
					elseif isArrayLike(item) then -- inferred equivalent call
						appendArray(dict[k], item) -- inferred equivalent call
					else
						shallowAssignFromNew(dict[k], item) -- inferred equivalent call
					end
				else
					if dict[k] == nil then
						dict[k] = {}
					end

					if isArrayLike(item) then -- inferred equivalent call
						appendArray(dict[k], item) -- inferred equivalent call
					else
						mergeInto(dict[k], item, callback, list)
					end
				end
			end

			table.remove(list)
		else
			dict[k] = item
		end
	end
end

function SduiInputDataMerge.merge(p, items, callback)
	local clone = table.clone(p)
	mergeInto(clone, items, callback, {})
	return clone
end

return SduiInputDataMerge