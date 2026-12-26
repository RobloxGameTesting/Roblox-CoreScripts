local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent

local friendRequestOriginSource = require(parent.ProfileInsights).Enums.FriendRequestOriginSource

local LocalizationService = game:GetService("LocalizationService")

local React = require(parent.React)

local useLocalization = require(parent.Localization).Hooks.useLocalization

local BuilderIcons = require(parent.BuilderIcons)
local Icon = BuilderIcons.Icon

local FFlagTFNonFriendsPermitted = require(TrustedContacts.Flags.FFlagTFNonFriendsPermitted)
local FFlagTFClassmatesProfileInsight = require(parent.SharedFlags).FFlagTFClassmatesProfileInsight

local v = {
	mutualFriends = Icon.TwoPeople,
	friendshipAgeUnixSeconds = Icon.Calendar,
	qrCode = Icon.SquaresGridQr,
	search = Icon.MagnifyingGlass,
	contacts = Icon.SmartphonePortrait,
	accountCreationDateUnixSeconds = Icon.CircleI,
	localizedCountryName = Icon.GlobeDetailed,
	isClassmate = if FFlagTFClassmatesProfileInsight then Icon.PersonGraduate else nil,
	notAFriend = if FFlagTFNonFriendsPermitted then Icon.TriangleExclamation else nil,
	noMutualFriends = if FFlagTFNonFriendsPermitted then Icon.TriangleExclamation else nil,
}

local function fn(key: string, list) -- 1 equivalent call inferred from this helper
	if key == "friendRequestOriginSource" then
		local key2
		if list == friendRequestOriginSource.QrCode then
			key2 = "qrCode"
		elseif list == friendRequestOriginSource.PhoneContactImporter then
			key2 = "contacts"
		elseif list == friendRequestOriginSource.PlayerSearch then
			key2 = "search"
		end
		return v[key2]
	end
	return v[key]
end

local function fn2(kind: string, list, localization)
	local v

	if kind == "friendshipAgeUnixSeconds" then
		return localization.connectedDuration
	elseif kind == "friendRequestOriginSource" then
		if list == friendRequestOriginSource.QrCode then
			v = localization.fromQrCode
		elseif list == friendRequestOriginSource.PhoneContactImporter then
			v = localization.fromContacts
		elseif list == friendRequestOriginSource.PlayerSearch then
			v = localization.fromSearch
		end
	elseif kind == "mutualFriends" then
		if #list > 1 then
			v = localization.mutualConnections
		elseif #list == 1 then
			v = localization.singularMutualConnection
		end
	elseif kind == "localizedCountryName" then
		return list
	elseif kind == "accountCreationDateUnixSeconds" then
		return localization.joinedInYear
	elseif FFlagTFClassmatesProfileInsight and kind == "isClassmate" then
		v = if list then localization.classmates else nil
	end

	return v
end

local function useProfileInsightsToIconsAndTexts(p)
	local connectedDuration = React.useMemo(function()
		if p.friendshipAgeUnixSeconds then
			local elapsed = DateTime.now().UnixTimestamp - p.friendshipAgeUnixSeconds or 0
			local num = math.floor(elapsed / 31_536_000)
			local num2 = math.floor(elapsed / 2_592_000)
			local num3 = math.floor(elapsed / 86400)

			if num > 1 then
				return { "Feature.Friends.Label.ConnectedNumYears", num = num }
			elseif num == 1 then
				return "Feature.Friends.Label.ConnectedOneYear"
			elseif num2 > 1 then
				return { "Feature.Friends.Label.ConnectedNumMonths", num = num2 }
			elseif num2 == 1 then
				return "Feature.Friends.Label.ConnectedOneMonth"
			elseif num3 > 1 then
				return { "Feature.Friends.Label.ConnectedNumDays", num = num3 }
			end
			return num3 == 1 and "Feature.Friends.Label.ConnectedOneDay" or "Feature.Friends.Label.NewFriend"
		end

		return nil
	end, { p.friendshipAgeUnixSeconds })

	local year = DateTime.fromUnixTimestamp(p.accountCreationDateUnixSeconds or 0)
		:FormatLocalTime("YYYY", LocalizationService.RobloxLocaleId)

	local localization = useLocalization({
		singularMutualConnection = "Feature.Friends.Label.MutualFriendTitle",
		mutualConnections = {
			"Feature.Friends.Label.MutualFriendsTitle",
			numConnections = p.mutualFriends and #p.mutualFriends or 0,
		},
		joinedInYear = { "Feature.Friends.Label.JoinedInYear", year = year },
		connectedDuration = connectedDuration,
		fromQrCode = "Feature.Friends.Description.FromQrCode",
		fromContacts = "Feature.Friends.Description.FromContacts",
		fromSearch = "Feature.PlayerSearchResults.Label.FromSearch",
		classmates = FFlagTFClassmatesProfileInsight and "Feature.Schools.Label.Classmates" or nil,
		notAFriend = FFlagTFNonFriendsPermitted and "Feature.Friends.Description.NotAFriend" or nil,
		noMutualFriends = FFlagTFNonFriendsPermitted and "Feature.Friends.Description.NoMutualFriends" or nil,
	})

	local result = {}
	return React.useMemo(function()
		for k, list in p do
			local icon = fn(k, list) -- inferred equivalent call
			local text = fn2(k, list, localization)

			if icon and text then
				table.insert(result, { icon = icon, text = text })
			end
		end

		if FFlagTFNonFriendsPermitted then
			if p.friendshipAgeUnixSeconds == nil then
				table.insert(result, {
					icon = v.notAFriend,
					text = localization.notAFriend,
				})
			end

			if p.mutualFriends == nil or next(p.mutualFriends) == nil then
				table.insert(result, {
					icon = v.noMutualFriends,
					text = localization.noMutualFriends,
				})
			end
		end

		return result
	end, { localization, p })
end

return useProfileInsightsToIconsAndTexts