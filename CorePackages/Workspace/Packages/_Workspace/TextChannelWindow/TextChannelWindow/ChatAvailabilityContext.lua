local Players = game:GetService("Players")

local Package = script.Parent.Parent
local React = require(Package.React)
local useEventConnection = require(Package.ReactUtils).useEventConnection

local reasons = {
	GeoBlocked = "geoBlocked",
	SettingsDisabled = "settingsOff",
	SettingsDisabledVpc = "parentalConsent",
	AgeCheckVpc = "parentalConsent",
	AgeVerificationRequired = "ageVerification",
	IdVerificationRequired = "ageVerification",
	AgeCheckGateExperiment = "ageVerification",
	Ineligible = "viewOnly",
	NoOne = "viewOnly",
}

local byReason = {
	geoBlocked = {
		key = "CoreScripts.TextChat.ChatWindow.ChatDisabled.RegionUnavailable",
		fallback = "You can only view system messages here. Chat is not available in your region.",
	},
	settingsOff = {
		key = "CoreScripts.TextChat.ChatWindow.ChatDisabled.SettingOff",
		fallback = "You can only view system messages here. Update your Communication settings to turn on chat.",
	},
	parentalConsent = {
		key = "CoreScripts.TextChat.ChatWindow.ChatDisabled.AskForPermission",
		fallback = "You can only view system messages here. Ask your parent for permission to chat in Communication settings.",
	},
	ageVerification = {
		key = "CoreScripts.TextChat.ChatWindow.ChatDisabled.GetAnAgeCheck",
		fallback = "You can only view system messages here. Get an age check to chat.",
	},
	viewOnly = {
		key = "CoreScripts.TextChat.ChatWindow.ChatDisabled.OnlyViewSystemMessages",
		fallback = "You can only view system messages here.",
	},
}

local function resolve(state: string) -- 1 equivalent call inferred from this helper
	local reason = reasons[state]
	local v = if reason then byReason[reason] else nil
	return {
		canChat = reason == nil,
		reason = reason,
		messageKey = if v then v.key else nil,
		messageFallback = if v then v.fallback else nil,
	}
end

local options = {
	canChat = true,
	reason = nil,
	messageKey = nil,
	messageFallback = nil,
}

local context = React.createContext(options)

local function Provider(props)
	local subjectPlayer = props.subjectPlayer or Players.LocalPlayer

	local state, setState = React.useState(function()
		if props.value ~= nil then
			return props.value
		end
		return if subjectPlayer then subjectPlayer.ChatAvailabilityStatus else "Enabled"
	end)

	useEventConnection(
		if props.value == nil and subjectPlayer then subjectPlayer:GetPropertyChangedSignal("ChatAvailabilityStatus") else nil,
		function()
			if subjectPlayer then
				setState(subjectPlayer.ChatAvailabilityStatus)
			end
		end,
		{}
	)

	React.useEffect(function()
		if props.value ~= nil then
			setState(props.value)
		end
	end, { props.value })

	local value = React.useMemo(function()
		return resolve(state) -- inferred equivalent call
	end, { state })

	return React.createElement(context.Provider, { value = value }, props.children)
end

local function useLocalUserChatAvailability()
	return React.useContext(context)
end

return {
	Context = context,
	Provider = Provider,
	resolve = resolve,
	useLocalUserChatAvailability = useLocalUserChatAvailability,
}