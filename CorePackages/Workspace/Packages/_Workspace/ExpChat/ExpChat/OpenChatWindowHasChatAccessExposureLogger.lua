local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SignalsReact = require(parent.SignalsReact)
local SocialExperiments = require(parent.SocialExperiments)

local ExpChatOpenChatWindowHasChatAccessExperimentation = SocialExperiments.ExpChatOpenChatWindowHasChatAccessExperimentation
local ExpChatFriendsTabFewFriendsUserExperimentation = SocialExperiments.ExpChatFriendsTabFewFriendsUserExperimentation
local GetFriendsTabVisibilityStore = require(parent.FriendsChat.GetFriendsTabVisibilityStore)

local GetChatStatusStore = require(ExpChat.Stores.GetChatStatusStore)
local isUserChatEnabled = require(ExpChat.isUserChatEnabled)

local FFlagExpChatOpenChatWindowHasChatAccessExposure = require(ExpChat.Flags.FFlagExpChatOpenChatWindowHasChatAccessExposure)

local FFlagExpChatFriendsTabFewFriendsUserExposure = require(parent.SharedFlags).FFlagExpChatFriendsTabFewFriendsUserExposure

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function selectIsChatWindowVisible(p)
	return p.ChatVisibility.isChatWindowEnabled.value
end

local function OpenChatWindowHasChatAccessExposureLogger()
	local result = useSelector(selectIsChatWindowVisible)
	local signalState = SignalsReact.useSignalState(GetChatStatusStore(false).getChatStatus)
	local userChatEnabled = isUserChatEnabled(signalState)

	local signalState2 = if FFlagExpChatFriendsTabFewFriendsUserExposure
		then SignalsReact.useSignalState(GetFriendsTabVisibilityStore(false).getIsEligibleForFewFriendsUserExposure)
		else false

	React.useEffect(function()
		if result and userChatEnabled then
			if FFlagExpChatOpenChatWindowHasChatAccessExposure then
				ExpChatOpenChatWindowHasChatAccessExperimentation.logExposure()
			end
			if signalState2 then
				ExpChatFriendsTabFewFriendsUserExperimentation.logExposure()
			end
		end
	end, { result, userChatEnabled, signalState2 })

	return nil
end

return OpenChatWindowHasChatAccessExposureLogger