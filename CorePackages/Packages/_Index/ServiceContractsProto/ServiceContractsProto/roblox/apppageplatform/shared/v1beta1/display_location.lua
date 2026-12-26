local proto = require(script.Parent.Parent.Parent.Parent.Parent.proto)
local typeRegistry = require(script.Parent.Parent.Parent.Parent.Parent.proto.typeRegistry)

local v = {}

v.DisplayLocation = {
	fromNumber = function(value: number): string?
		if value == 0 then
			return "DISPLAY_LOCATION_INVALID"
		elseif value == 1 then
			return "DISPLAY_LOCATION_GLOBAL"
		elseif value == 2 then
			return "DISPLAY_LOCATION_BADGE_SEE_ALL"
		elseif value == 3 then
			return "DISPLAY_LOCATION_BADGE_DETAILS"
		elseif value == 4 then
			return "DISPLAY_LOCATION_PROMPTS"
		elseif value == 5 then
			return "DISPLAY_LOCATION_EXPERIENCE_DETAILS"
		elseif value == 6 then
			return "DISPLAY_LOCATION_DEV_STORE_SEE_ALL"
		elseif value == 7 then
			return "DISPLAY_LOCATION_CHARTS"
		elseif value == 8 then
			return "DISPLAY_LOCATION_EVENT_DETAILS"
		elseif value == 9 then
			return "DISPLAY_LOCATION_MARKETPLACE_LANDING"
		elseif value == 10 then
			return "DISPLAY_LOCATION_SEARCH_RESULTS"
		elseif value == 11 then
			return "DISPLAY_LOCATION_SEARCH_LANDING"
		elseif value == 12 then
			return "DISPLAY_LOCATION_SPOTLIGHT"
		elseif value == 13 then
			return "DISPLAY_LOCATION_HOME"
		elseif value == 14 then
			return "DISPLAY_LOCATION_SPOTLIGHT_COLLECTION"
		elseif value == 15 then
			return "DISPLAY_LOCATION_PARTY_CHAT"
		elseif value == 16 then
			return "DISPLAY_LOCATION_MARKETPLACE_FAVORITES_SAVED"
		elseif value == 17 then
			return "DISPLAY_LOCATION_PRE_AUTH_LANDING"
		elseif value == 18 then
			return "DISPLAY_LOCATION_SETTINGS"
		elseif value == 19 then
			return "DISPLAY_LOCATION_BUILD"
		elseif value == 20 then
			return "DISPLAY_LOCATION_COMMUNITY_PROFILE"
		elseif value == 21 then
			return "DISPLAY_LOCATION_MARKETPLACE_ITEM_DETAILS"
		elseif value == 22 then
			return "DISPLAY_LOCATION_HOME_SORT_DETAIL"
		elseif value == 23 then
			return "DISPLAY_LOCATION_SANDBOX"
		elseif value == 24 then
			return "DISPLAY_LOCATION_GROUP_PROFILE"
		elseif value == 25 then
			return "DISPLAY_LOCATION_SEARCH_AUTOCOMPLETE"
		elseif value == 26 then
			return "DISPLAY_LOCATION_EXPERIENCE_LEADERBOARD_SEE_ALL"
		elseif value == 27 then
			return "DISPLAY_LOCATION_CREATOR_EXPERIENCE_SETTINGS"
		elseif value == 28 then
			return "DISPLAY_LOCATION_BUY_ROBUX"
		elseif value == 29 then
			return "DISPLAY_LOCATION_USER_LIBRARY"
		elseif value == 30 then
			return "DISPLAY_LOCATION_PERKS"
		elseif value == 31 then
			return "DISPLAY_LOCATION_NOTIFICATION_STREAM"
		elseif value == 32 then
			return "DISPLAY_LOCATION_USER_PROFILE_FRIEND_RECOMMENDATIONS"
		elseif value == 33 then
			return "DISPLAY_LOCATION_GAME_ITEM_DETAILS"
		elseif value == 34 then
			return "DISPLAY_LOCATION_CAMPAIGN"
		elseif value == 35 then
			return "DISPLAY_LOCATION_PARENTAL_CONTROLS"
		elseif value == 36 then
			return "DISPLAY_LOCATION_USER_PROFILE"
		elseif value == 37 then
			return "DISPLAY_LOCATION_REPLAY"
		end
		return nil
	end,

	toNumber = function(kind: string)
		if kind == "DISPLAY_LOCATION_INVALID" then
			return 0
		elseif kind == "DISPLAY_LOCATION_GLOBAL" then
			return 1
		elseif kind == "DISPLAY_LOCATION_BADGE_SEE_ALL" then
			return 2
		elseif kind == "DISPLAY_LOCATION_BADGE_DETAILS" then
			return 3
		elseif kind == "DISPLAY_LOCATION_PROMPTS" then
			return 4
		elseif kind == "DISPLAY_LOCATION_EXPERIENCE_DETAILS" then
			return 5
		elseif kind == "DISPLAY_LOCATION_DEV_STORE_SEE_ALL" then
			return 6
		elseif kind == "DISPLAY_LOCATION_CHARTS" then
			return 7
		elseif kind == "DISPLAY_LOCATION_EVENT_DETAILS" then
			return 8
		elseif kind == "DISPLAY_LOCATION_MARKETPLACE_LANDING" then
			return 9
		elseif kind == "DISPLAY_LOCATION_SEARCH_RESULTS" then
			return 10
		elseif kind == "DISPLAY_LOCATION_SEARCH_LANDING" then
			return 11
		elseif kind == "DISPLAY_LOCATION_SPOTLIGHT" then
			return 12
		elseif kind == "DISPLAY_LOCATION_HOME" then
			return 13
		elseif kind == "DISPLAY_LOCATION_SPOTLIGHT_COLLECTION" then
			return 14
		elseif kind == "DISPLAY_LOCATION_PARTY_CHAT" then
			return 15
		elseif kind == "DISPLAY_LOCATION_MARKETPLACE_FAVORITES_SAVED" then
			return 16
		elseif kind == "DISPLAY_LOCATION_PRE_AUTH_LANDING" then
			return 17
		elseif kind == "DISPLAY_LOCATION_SETTINGS" then
			return 18
		elseif kind == "DISPLAY_LOCATION_BUILD" then
			return 19
		elseif kind == "DISPLAY_LOCATION_COMMUNITY_PROFILE" then
			return 20
		elseif kind == "DISPLAY_LOCATION_MARKETPLACE_ITEM_DETAILS" then
			return 21
		elseif kind == "DISPLAY_LOCATION_HOME_SORT_DETAIL" then
			return 22
		elseif kind == "DISPLAY_LOCATION_SANDBOX" then
			return 23
		elseif kind == "DISPLAY_LOCATION_GROUP_PROFILE" then
			return 24
		elseif kind == "DISPLAY_LOCATION_SEARCH_AUTOCOMPLETE" then
			return 25
		elseif kind == "DISPLAY_LOCATION_EXPERIENCE_LEADERBOARD_SEE_ALL" then
			return 26
		elseif kind == "DISPLAY_LOCATION_CREATOR_EXPERIENCE_SETTINGS" then
			return 27
		elseif kind == "DISPLAY_LOCATION_BUY_ROBUX" then
			return 28
		elseif kind == "DISPLAY_LOCATION_USER_LIBRARY" then
			return 29
		elseif kind == "DISPLAY_LOCATION_PERKS" then
			return 30
		elseif kind == "DISPLAY_LOCATION_NOTIFICATION_STREAM" then
			return 31
		elseif kind == "DISPLAY_LOCATION_USER_PROFILE_FRIEND_RECOMMENDATIONS" then
			return 32
		elseif kind == "DISPLAY_LOCATION_GAME_ITEM_DETAILS" then
			return 33
		elseif kind == "DISPLAY_LOCATION_CAMPAIGN" then
			return 34
		elseif kind == "DISPLAY_LOCATION_PARENTAL_CONTROLS" then
			return 35
		elseif kind == "DISPLAY_LOCATION_USER_PROFILE" then
			return 36
		elseif kind == "DISPLAY_LOCATION_REPLAY" then
			return 37
		end
		return kind
	end,

	fromName = function(kind: string): string?
		if kind == "DISPLAY_LOCATION_INVALID" then
			return "DISPLAY_LOCATION_INVALID"
		elseif kind == "DISPLAY_LOCATION_GLOBAL" then
			return "DISPLAY_LOCATION_GLOBAL"
		elseif kind == "DISPLAY_LOCATION_BADGE_SEE_ALL" then
			return "DISPLAY_LOCATION_BADGE_SEE_ALL"
		elseif kind == "DISPLAY_LOCATION_BADGE_DETAILS" then
			return "DISPLAY_LOCATION_BADGE_DETAILS"
		elseif kind == "DISPLAY_LOCATION_PROMPTS" then
			return "DISPLAY_LOCATION_PROMPTS"
		elseif kind == "DISPLAY_LOCATION_EXPERIENCE_DETAILS" then
			return "DISPLAY_LOCATION_EXPERIENCE_DETAILS"
		elseif kind == "DISPLAY_LOCATION_DEV_STORE_SEE_ALL" then
			return "DISPLAY_LOCATION_DEV_STORE_SEE_ALL"
		elseif kind == "DISPLAY_LOCATION_CHARTS" then
			return "DISPLAY_LOCATION_CHARTS"
		elseif kind == "DISPLAY_LOCATION_EVENT_DETAILS" then
			return "DISPLAY_LOCATION_EVENT_DETAILS"
		elseif kind == "DISPLAY_LOCATION_MARKETPLACE_LANDING" then
			return "DISPLAY_LOCATION_MARKETPLACE_LANDING"
		elseif kind == "DISPLAY_LOCATION_SEARCH_RESULTS" then
			return "DISPLAY_LOCATION_SEARCH_RESULTS"
		elseif kind == "DISPLAY_LOCATION_SEARCH_LANDING" then
			return "DISPLAY_LOCATION_SEARCH_LANDING"
		elseif kind == "DISPLAY_LOCATION_SPOTLIGHT" then
			return "DISPLAY_LOCATION_SPOTLIGHT"
		elseif kind == "DISPLAY_LOCATION_HOME" then
			return "DISPLAY_LOCATION_HOME"
		elseif kind == "DISPLAY_LOCATION_SPOTLIGHT_COLLECTION" then
			return "DISPLAY_LOCATION_SPOTLIGHT_COLLECTION"
		elseif kind == "DISPLAY_LOCATION_PARTY_CHAT" then
			return "DISPLAY_LOCATION_PARTY_CHAT"
		elseif kind == "DISPLAY_LOCATION_MARKETPLACE_FAVORITES_SAVED" then
			return "DISPLAY_LOCATION_MARKETPLACE_FAVORITES_SAVED"
		elseif kind == "DISPLAY_LOCATION_PRE_AUTH_LANDING" then
			return "DISPLAY_LOCATION_PRE_AUTH_LANDING"
		elseif kind == "DISPLAY_LOCATION_SETTINGS" then
			return "DISPLAY_LOCATION_SETTINGS"
		elseif kind == "DISPLAY_LOCATION_BUILD" then
			return "DISPLAY_LOCATION_BUILD"
		elseif kind == "DISPLAY_LOCATION_COMMUNITY_PROFILE" then
			return "DISPLAY_LOCATION_COMMUNITY_PROFILE"
		elseif kind == "DISPLAY_LOCATION_MARKETPLACE_ITEM_DETAILS" then
			return "DISPLAY_LOCATION_MARKETPLACE_ITEM_DETAILS"
		elseif kind == "DISPLAY_LOCATION_HOME_SORT_DETAIL" then
			return "DISPLAY_LOCATION_HOME_SORT_DETAIL"
		elseif kind == "DISPLAY_LOCATION_SANDBOX" then
			return "DISPLAY_LOCATION_SANDBOX"
		elseif kind == "DISPLAY_LOCATION_GROUP_PROFILE" then
			return "DISPLAY_LOCATION_GROUP_PROFILE"
		elseif kind == "DISPLAY_LOCATION_SEARCH_AUTOCOMPLETE" then
			return "DISPLAY_LOCATION_SEARCH_AUTOCOMPLETE"
		elseif kind == "DISPLAY_LOCATION_EXPERIENCE_LEADERBOARD_SEE_ALL" then
			return "DISPLAY_LOCATION_EXPERIENCE_LEADERBOARD_SEE_ALL"
		elseif kind == "DISPLAY_LOCATION_CREATOR_EXPERIENCE_SETTINGS" then
			return "DISPLAY_LOCATION_CREATOR_EXPERIENCE_SETTINGS"
		elseif kind == "DISPLAY_LOCATION_BUY_ROBUX" then
			return "DISPLAY_LOCATION_BUY_ROBUX"
		elseif kind == "DISPLAY_LOCATION_USER_LIBRARY" then
			return "DISPLAY_LOCATION_USER_LIBRARY"
		elseif kind == "DISPLAY_LOCATION_PERKS" then
			return "DISPLAY_LOCATION_PERKS"
		elseif kind == "DISPLAY_LOCATION_NOTIFICATION_STREAM" then
			return "DISPLAY_LOCATION_NOTIFICATION_STREAM"
		elseif kind == "DISPLAY_LOCATION_USER_PROFILE_FRIEND_RECOMMENDATIONS" then
			return "DISPLAY_LOCATION_USER_PROFILE_FRIEND_RECOMMENDATIONS"
		elseif kind == "DISPLAY_LOCATION_GAME_ITEM_DETAILS" then
			return "DISPLAY_LOCATION_GAME_ITEM_DETAILS"
		elseif kind == "DISPLAY_LOCATION_CAMPAIGN" then
			return "DISPLAY_LOCATION_CAMPAIGN"
		elseif kind == "DISPLAY_LOCATION_PARENTAL_CONTROLS" then
			return "DISPLAY_LOCATION_PARENTAL_CONTROLS"
		elseif kind == "DISPLAY_LOCATION_USER_PROFILE" then
			return "DISPLAY_LOCATION_USER_PROFILE"
		elseif kind == "DISPLAY_LOCATION_REPLAY" then
			return "DISPLAY_LOCATION_REPLAY"
		end
		return nil
	end,
}

return { DisplayLocation = v.DisplayLocation }