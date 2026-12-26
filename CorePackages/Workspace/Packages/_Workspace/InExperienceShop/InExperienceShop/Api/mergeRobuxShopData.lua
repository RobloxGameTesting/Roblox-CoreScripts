local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local Constants = require(InExperienceShop.Constants)
local Types = require(InExperienceShop.Types)

local ROBUX_CATEGORY_NAME = Constants.ROBUX_CATEGORY_NAME

local function isRobuxNamed(item): boolean -- 2 equivalent calls inferred from this helper
	return item.name == ROBUX_CATEGORY_NAME
end

local function findRobux(list) -- 2 equivalent calls inferred from this helper
	for _, item in ipairs(list) do
		if isRobuxNamed(item) then -- inferred equivalent call
			return item
		end
	end
	return nil
end

local function replaceOrRemoveRobux(list, robux)
	local result = table.create(#list)
	local flag = false
	for _, item in ipairs(list) do
		if isRobuxNamed(item) then -- inferred equivalent call
			if robux ~= nil then
				table.insert(result, robux)
			end
			flag = true
		else
			table.insert(result, item)
		end
	end
	if not flag and robux ~= nil then
		table.insert(result, robux)
	end
	return result
end

local function mergeRobuxShopData(list, list2, p)
	local robux = findRobux(p.sections) -- inferred equivalent call
	local robux2 = if robux ~= nil then findRobux(p.categories) else nil -- inferred equivalent call
	return replaceOrRemoveRobux(list, robux2), replaceOrRemoveRobux(list2, robux)
end

return mergeRobuxShopData