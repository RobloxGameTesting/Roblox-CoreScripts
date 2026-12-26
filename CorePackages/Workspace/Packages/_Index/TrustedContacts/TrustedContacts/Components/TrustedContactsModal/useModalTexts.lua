local TrustedContacts = script:FindFirstAncestor("TrustedContacts")
local parent = TrustedContacts.Parent
local React = require(parent.React)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Enums = require(TrustedContacts.Enums)
local TrustedConnectionStatus = Enums.TrustedConnectionStatus

local function useModalTexts(key: string?)
	local localization = useLocalization({
		addTFHeader = "Feature.Friends.TrustedFriend.Label.AddTrustedFriend",
		addTFBody = "Feature.Friends.Description.DoMoreWithTrustedFriends",
		acceptTFHeader = "Feature.Friends.TrustedFriend.AddBack.Header",
		acceptTFBody = "Feature.Friends.Description.TrustedFriendsRequestModalBody",
		newTFHeader = "Feature.Friends.TrustedFriend.Info.Modal.Header",
		newTFBody = "Feature.Friends.Description.YouCanDoMoreWithTrustedFriends",
	})

	local result = React.useMemo(function()
		return {
			[TrustedConnectionStatus.Friends] = {
				header = localization.addTFHeader,
				description = localization.addTFBody,
			},
			[TrustedConnectionStatus.RequestReceived] = {
				header = localization.acceptTFHeader,
				description = localization.acceptTFBody,
			},
			[TrustedConnectionStatus.TrustedFriends] = {
				header = localization.newTFHeader,
				description = localization.newTFBody,
			},
		}
	end, { localization })

	local v = if key then result[key] else nil

	return {
		header = if v then v.header else "",
		description = if v then v.description else "",
	}
end

return useModalTexts