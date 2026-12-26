local Groups = script:FindFirstAncestor("Groups")
local parent = Groups.Parent

local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local TextKeys = require(Groups.Common.TextKeys)

local function useMembersFollowersLabel(data)
	local hasSocialModules = data.hasSocialModules
	local count = data.count
	local truncatedCount = data.truncatedCount
	local capitalize = data.capitalize or false

	local noun = React.useMemo(function()
		local flag = count == 1
		if hasSocialModules then
			if flag then
				return if capitalize then TextKeys.LabelMember else TextKeys.LabelMemberLowerCase
			end
			return if capitalize then TextKeys.LabelMemberCapitalPlural else TextKeys.LabelMemberLowerCasePlural
		end

		if flag then
			return if capitalize then TextKeys.LabelFollowerCapital else TextKeys.LabelFollower
		end
		return if capitalize then TextKeys.LabelFollowerCapitalPlural else TextKeys.LabelFollowerPlural
	end, { count, capitalize, hasSocialModules })

	local localization = useLocalization({ noun = noun })

	local text = React.useMemo(function(): string
		local v = if truncatedCount and truncatedCount ~= "" then truncatedCount else tostring(count)
		return `{v} {localization.noun}`
	end, { truncatedCount, count, localization.noun })

	return text
end

return useMembersFollowersLabel