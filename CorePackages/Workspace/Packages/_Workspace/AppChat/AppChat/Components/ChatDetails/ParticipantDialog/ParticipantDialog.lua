local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)

local Foundation = require(parent.Foundation)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local InputHandlers = require(parent.InputHandlers)
local Logger = require(script.Parent.Logger)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local useLayerCollector = require(parent.UIBlox).Core.Layout.LayerCollector.useLayerCollector
local useTelemetry = require(AppChat.Telemetry.useTelemetry)
local ChatDetailsTelemetryEvents = require(AppChat.Components.ChatDetails.ChatDetailsTelemetryEvents)
local ChatDialogTelemetryLayer = require(AppChat.Telemetry.Layers.ChatDialogTelemetryLayer)

local Menu = Foundation.Menu
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local InputSize = Foundation.Enums.InputSize

local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local useAppFocusRoot = FocusNavigationUtils.useAppFocusRoot

local udim = UDim.new(0, 400)

local v = {
	conversationId = nil,
	participantId = nil,
	anchorRef = nil,
	showRemoveUserButton = false,
	showViewProfileButton = true,
	showChatButton = false,
	showTrustedFriendButton = false,
	isWideMode = false,
	unitTestScreenSize = nil,
	viewProfileText = "localizedText.ViewProfile",
	chatText = "localizedText.Chat",
	reportUserText = "localizedText.ReportUser",
	removeFromGroupText = "localizedText.RemoveFromGroup",
	trustedFriendText = "localizedText.AddTrustedFriend",
	isTrustedFriendButtonDisabled = false,

	openViewProfile = function(_)
		Logger:warning("openViewProfile was not passed to ParticipantDialog")
	end,
	openChat = function(...)
		Logger:warning("openChat was not passed to ParticipantDialog")
	end,
	openReportUser = function(...)
		Logger:warning("openReportUser was not passed to ParticipantDialog")
	end,
	openRemoveUserDialog = function(...)
		Logger:warning("openRemoveUserDialog was not passed to ParticipantDialog")
	end,
	openTrustedFriend = function(...)
		Logger:warning("openTrustedFriend was not passed to ParticipantDialog")
	end,
	onDismiss = function(_)
		Logger:warning("onDismiss was not passed to ParticipantDialog")
	end,
}

function ParticipantDialog(p)
	local joined = Cryo.Dictionary.join(v, p)
	local telemetry = useTelemetry(ChatDialogTelemetryLayer.Context)
	local ref = React.useRef(nil)
	local layerCollector = useLayerCollector()
	local state, setState = React.useState(true)
	local conversationId = joined.conversationId
	local participantId = joined.participantId
	local showRemoveUserButton = joined.showRemoveUserButton
	local unitTestScreenSize = joined.unitTestScreenSize or layerCollector.absoluteSize
	local anchorRef = if joined.anchorRef and joined.anchorRef.current then joined.anchorRef else nil
	local onDismiss = joined.onDismiss or function() end

	local function onPressedOutside() -- 1 equivalent call inferred from this helper
		setState(false)
		onDismiss()
	end

	local customEventHandlers = {
		[FocusNavigationEventNameEnum.NavigateBack] = {
			handler = InputHandlers.onRelease(function(p)
				p.cancelled = true
				onPressedOutside() -- inferred equivalent call
			end),
		},
	}
	local ref2 = useAppFocusRoot({
		surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isFocusable = state,
		customEventHandlers = customEventHandlers,
	})

	local ref3 = React.useRef(false)

	local items = {}
	local function onDisabledActivated() end

	local function insertAction(text: string?, callback, isDisabled: boolean?) -- 5 equivalent calls inferred from this helper
		table.insert(items, {
			text = text,
			isDisabled = isDisabled,
			onActivated = if isDisabled
				then onDisabledActivated
				else function()
					if ref3.current then
						return
					end
					ref3.current = true
					setState(false)
					if callback then
						callback()
					end
				end,
		})
	end

	if joined.showViewProfileButton then
		insertAction(joined.viewProfileText, function() -- inferred equivalent call
			Logger:info("User activated viewProfile | userId: {}", participantId)
			joined.openViewProfile(participantId)
		end)
	end

	if joined.showTrustedFriendButton then
		insertAction(joined.trustedFriendText, function() -- inferred equivalent call
			Logger:info("User activated openTrustedFriend | userId: {}", participantId)
			joined.openTrustedFriend(participantId)
		end, joined.isTrustedFriendButtonDisabled)
	end

	if joined.showChatButton then
		insertAction(joined.chatText, function() -- inferred equivalent call
			Logger:info("User activated openChat | userId: {}", participantId)
			telemetry.emit(ChatDetailsTelemetryEvents.ParticipantDialogChatClicked, {})
			joined.openChat(participantId)
		end)
	end

	insertAction(joined.reportUserText, function() -- inferred equivalent call
		Logger:info("User activated reportUser | userId: {}, conversationId: {}", participantId, conversationId)
		telemetry.emit(ChatDetailsTelemetryEvents.ParticipantDialogReportUserClicked, {})
		joined.openReportUser(participantId, conversationId)
	end)

	if showRemoveUserButton then
		insertAction(joined.removeFromGroupText, function() -- inferred equivalent call
			joined.openRemoveUserDialog(participantId, conversationId)
		end)
	end

	if anchorRef then
		local absolutePosition = anchorRef.current.AbsolutePosition
		local absoluteSize = anchorRef.current.AbsoluteSize
		local y = absolutePosition.Y + absoluteSize.Y / 2
		local y2 = unitTestScreenSize.Y
		local side = if y > y2 / 2 then PopoverSide.Top else PopoverSide.Bottom

		return (React.createElement(Menu, {
			align = PopoverAlign.End,
			anchorRef = anchorRef,
			isOpen = state,
			items = items,
			onPressedOutside = onPressedOutside,
			ref = ref2,
			side = side,
			size = InputSize.Medium,
			width = if joined.isWideMode then udim else nil,
		}))
	end

	return React.createElement(Foundation.View, {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {
		MenuAnchor = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Position = UDim2.new(0.5, 0, 1, -10),
			Size = UDim2.fromOffset(400, 1),
			ref = ref,
		}),
		Menu = React.createElement(Menu, {
			align = PopoverAlign.Center,
			anchorRef = ref,
			isOpen = state,
			items = items,
			onPressedOutside = onPressedOutside,
			ref = ref2,
			side = PopoverSide.Top,
			size = InputSize.Medium,
			width = if joined.isWideMode then udim else nil,
		}),
	})
end

return memo(ParticipantDialog)