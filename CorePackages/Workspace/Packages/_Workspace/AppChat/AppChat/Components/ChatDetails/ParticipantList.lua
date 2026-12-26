local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local SocialLibraries = require(AppChat.SocialLibraries)
local Cryo = require(parent.Cryo)
local DataHydration = require(parent.DataHydration)
local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)
local userModel = require(parent.UserLib).Models.UserModel
local memo = React.memo
local useLocalization = require(parent.Localization).Hooks.useLocalization

local Logger = require(script.Parent.Logger)
local presenceSortComparator = SocialLibraries.Utils.presenceSortComparator

local SortedList = SocialLibraries.Components.SortedList
local ParticipantEntryRightFrame = require(script.Parent.ParticipantEntryRightFrame)
local ParticipantEntry = require(script.Parent.ParticipantEntry)
local FFlagDebugAppChatEnableDomLocators = require(AppChat.Flags.FFlagDebugAppChatEnableDomLocators)
local DomLocators = require(AppChat.Utils.DomLocators)

local PresenceType = DataHydration.Presence.PresenceEnums.PresenceType

local presenceStore = DataHydration.Presence.PresenceStore.get()

local dict = {
	[PresenceType.Offline] = userModel.PresenceType.OFFLINE,
	[PresenceType.Online] = userModel.PresenceType.ONLINE,
	[PresenceType.InGame] = userModel.PresenceType.IN_GAME,
	[PresenceType.InStudio] = userModel.PresenceType.IN_STUDIO,
}

local v = {
	entries = {},
	entryHeight = 64,

	onEntryActivated = function(_, _)
		Logger:warning("onEntryActivated was not passed to ParticipantList")
	end,
	pendingKey = "Feature.Chat.Label.Pending",
	invitedKey = "Feature.SettingsHub.Label.Invited",

	sortComparator = presenceSortComparator,
	LayoutOrder = 0,
}

function ParticipantList(p)
	local joined = Cryo.Dictionary.join(v, p)
	local onEntryActivated = joined.onEntryActivated or v.onEntryActivated
	local ref = React.useRef({})

	local localization = useLocalization({
		pendingLabelText = joined.pendingKey,
		invitedLabelText = joined.invitedKey,
	})

	local computed = React.useMemo(function()
		return Signals.createComputed(function(p)
			local result = {}
			for _, entry in pairs(joined.entries) do
				local id = tostring(entry.id)
				local data = presenceStore.GetPresenceByUserId(id).data(p)
				if data then
					result[id] = dict[data.userPresenceType]
				end
			end
			return result
		end)
	end, { joined.entries })

	local signalState = SignalsReact.useSignalState(computed)

	local function fn(id: string) -- 2 equivalent calls inferred from this helper
		if ref.current[id] == nil then
			ref.current[id] = React.createRef()
		end

		return ref.current[id]
	end

	local function renderEntry(props, _)
		local isInvited = props.metadata and props.metadata.isInvited
		local id = tostring(props.id)
		local props2 = {
			userId = props.id,
			statusText = if isInvited then localization.invitedLabelText else nil,
		}
		local result = fn(id) -- inferred equivalent call
		local flag = joined.activeParticipantId == id
		function props2.onActivated()
			if not flag then
				onEntryActivated(props, result)
			end
		end

		return React.createElement(ParticipantEntry, props2, props.children)
	end

	local entries = {}

	for _, entry in pairs(joined.entries) do
		local v2 = ({})
		v2.presence = signalState and signalState[tostring(entry.id)] or nil
		local shouldShowDots = not entry.isLocalUser
		local isPending = entry.metadata and entry.metadata.isPending
		if shouldShowDots or isPending then
			local props = {
				labelText = if isPending then localization.pendingLabelText else nil,
				shouldShowDots = shouldShowDots,
				testId = if FFlagDebugAppChatEnableDomLocators and shouldShowDots
					then DomLocators.chatDetailsParticipantMoreButton(entry.displayName)
					else nil,
			}

			if shouldShowDots then
				local dotsRef = fn(tostring(entry.id)) -- inferred equivalent call
				props.dotsRef = dotsRef
				function props.onDotsActivated()
					onEntryActivated(entry, dotsRef)
				end
			else
				props.dotsRef = nil
				props.onDotsActivated = nil
			end

			v2.children = {
				rightFrame = React.createElement(ParticipantEntryRightFrame, props),
			}
		end

		table.insert(entries, Cryo.Dictionary.join(v2, entry))
	end

	return React.createElement(SortedList, {
		entries = entries,
		entryHeight = joined.entryHeight,
		renderEntry = renderEntry,
		sortComparator = joined.sortComparator,
		LayoutOrder = joined.LayoutOrder,
	})
end
return memo(ParticipantList)