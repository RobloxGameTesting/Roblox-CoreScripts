local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent
local React = require(parent.React)

local AppChatAccountSettingsEventReceiver = require(script.Parent.AppChatAccountSettingsEventReceiver)
local AppChatInterventionEventReceiver = require(script.Parent.AppChatInterventionEventReceiver)
local AppChatThirdPartySettingsEventReceiver = require(script.Parent.AppChatThirdPartySettingsEventReceiver)
local AppChatNotificationEventReceiver = require(script.Parent.AppChatNotificationEventReceiver)
local AppChatRemoveThirdPartyRestriction = require(script.Parent.AppChatRemoveThirdPartyRestriction)

local FFlagAppChatFriendsTabIxpEnabled = require(AppChat.Flags.FFlagAppChatFriendsTabIxpEnabled)

local FriendsChatExperimentExposureEventReceiver
local function getFriendsChatExperimentExposureEventReceiver() -- 1 equivalent call inferred from this helper
	if FriendsChatExperimentExposureEventReceiver == nil then
		FriendsChatExperimentExposureEventReceiver = require(script.Parent.FriendsChatExperimentExposureEventReceiver)
	end
	return FriendsChatExperimentExposureEventReceiver
end

local FFlagEnableShareSheet = require(parent.SharedFlags).FFlagEnableShareSheet

local ExternalChatMessageSenderRegistration =
	if FFlagEnableShareSheet then require(script.Parent.ExternalChatMessageSenderRegistration) else nil

local FFlagFriendsCallingClientGate_DEV = require(parent.SharedFlags).FFlagFriendsCallingClientGate_DEV
local FFlagAppChatEphemeralSessionCoordinator = require(AppChat.Flags.FFlagAppChatEphemeralSessionCoordinator)

local FFlagFriendsCallingCallPip = require(parent.FriendsCalling.FFlagFriendsCallingCallPip)

local EphemeralSessionCoordinator = if FFlagAppChatEphemeralSessionCoordinator and FFlagFriendsCallingClientGate_DEV and FFlagFriendsCallingCallPip
	then require(parent.EphemeralSessionCoordinator.EphemeralSessionCoordinator)
	else nil

local ThirdPartyUserService = game:GetService("ThirdPartyUserService")

local function AppChatPersistentEventReceivers(props)
	return React.createElement(React.Fragment, nil, {
		accountSettings = React.createElement(AppChatAccountSettingsEventReceiver, {
			isInExperience = props.isInExperience,
		}),
		intervention = React.createElement(AppChatInterventionEventReceiver, {}),
		thirdPartySettings = React.createElement(
			if ThirdPartyUserService ~= nil and ThirdPartyUserService:IsChatRestrictionSupported() then AppChatThirdPartySettingsEventReceiver else AppChatRemoveThirdPartyRestriction
		),

		notification = React.createElement(AppChatNotificationEventReceiver, {
			isInExperience = props.isInExperience,
		}),
		friendsChatExperimentExposure = if FFlagAppChatFriendsTabIxpEnabled and props.isInExperience
			then React.createElement(getFriendsChatExperimentExposureEventReceiver()) -- inferred equivalent call
			else nil,

		externalChatMessageSenderRegistration = if FFlagEnableShareSheet
			then React.createElement(ExternalChatMessageSenderRegistration, {
				isInExperience = props.isInExperience,
			})
			else nil,

		ephemeralSessionCoordinator = if FFlagAppChatEphemeralSessionCoordinator and FFlagFriendsCallingClientGate_DEV and FFlagFriendsCallingCallPip
			then React.createElement(EphemeralSessionCoordinator)
			else nil,
	})
end

return AppChatPersistentEventReceivers