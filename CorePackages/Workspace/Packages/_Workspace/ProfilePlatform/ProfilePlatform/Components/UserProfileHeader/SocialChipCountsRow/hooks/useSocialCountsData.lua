local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Localization = require(parent.Localization)

local Enums = require(ProfilePlatform.Common.Enums)
local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local useProfileJson = require(ProfilePlatform.Hooks.useProfileJson)
local useLocalization = Localization.Hooks.useLocalization
local abbreviateCount = Localization.abbreviateCount

local SocialCountsConfig = require(script.Parent.Parent.config.SocialCountsConfig)
local FFlagProfilePlatformGracefulVisibility = require(ProfilePlatform.Flags.FFlagProfilePlatformGracefulVisibility)

local function useSocialCountsData(_: string, flag: boolean, flag2: boolean, mutualFriendIds)
	local counts = useProfileJsonComponent(Enums.Components.UserProfileHeader).counts
	local hasComponent = true
	if FFlagProfilePlatformGracefulVisibility then
		local profileJson = useProfileJson()
		hasComponent = profileJson.components ~= nil and profileJson.components[Enums.Components.Friends] ~= nil
	end

	local result = React.useMemo(function()
		return Cryo.Dictionary.map(SocialCountsConfig.RowConfig, function(p)
			return p.textKey
		end)
	end, {})

	local localization = useLocalization(result)

	local result2 = React.useMemo(function()
		return Cryo.Dictionary.map(SocialCountsConfig.RowConfig, function(p)
			return p.singleTextKey
		end)
	end, {})

	local localization2 = useLocalization(result2)

	return React.useMemo(function()
		local result = {}

		for fieldName, count in counts do
			local entry = SocialCountsConfig.RowConfig[fieldName]
			if not entry then
				continue
			end

			local v = counts[entry.enabledKey]
			if v == nil then
				v = true
			end
			if FFlagProfilePlatformGracefulVisibility and fieldName == "friendsCount" then
				v = v and hasComponent
			end

			local text = localization[fieldName]
			if count == 1 and localization2[fieldName] then
				text = localization2[fieldName]
			end

			local leading
			if entry.getLeading and mutualFriendIds then
				leading = entry.getLeading({ mutualFriendIds = mutualFriendIds })
			end

			table.insert(result, {
				fieldName = fieldName,
				count = abbreviateCount(count),
				text = text,
				layoutOrder = entry.layoutOrder,
				leading = leading,
				isDisabled = entry.getIsDisabled(flag2, flag, v),
			})
		end

		table.sort(result, function(a, b)
			return a.layoutOrder < b.layoutOrder
		end)

		return result
	end, {
		counts,
		localization,
		localization2,
		flag2,
		flag,
		mutualFriendIds,
		hasComponent,
	})
end

return useSocialCountsData