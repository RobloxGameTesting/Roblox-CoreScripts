local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Display = require(parent.Display)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local SignalsReact = require(parent.SignalsReact)

local BuildPillMenu = require(script.Parent.BuildPillMenu)
local BuildPillMenuPageHost = require(script.Parent.BuildPillMenuPageHost)
local GetBuildPillMenuPortalStore = require(BuildExperience.Stores.GetBuildPillMenuPortalStore)
local FFlagBuildPublishNavigationSheet = require(BuildExperience.Flags.FFlagBuildPublishNavigationSheet)
local FFlagBuildExperienceAdsAndRobuxTelemetry = require(BuildExperience.Flags.FFlagBuildExperienceAdsAndRobuxTelemetry)
local FFlagBuildPublishSheetReturnOnBack = require(BuildExperience.Flags.FFlagBuildPublishSheetReturnOnBack)

local PublishSheetController = if FFlagBuildPublishNavigationSheet
	then require(BuildExperience.Components.PublishSheet.PublishSheetController)
	else nil

local View = Foundation.View
local useOverlay = Foundation.Hooks.useOverlay
local useStyleSheet = Foundation.Hooks.useStyleSheet
local useTokens = Foundation.Hooks.useTokens

local function isSideSheet(signalState, signalState2: Vector2): boolean -- 1 equivalent call inferred from this helper
	return signalState ~= Enum.DisplaySize.Small or signalState2.X > signalState2.Y
end

local function getOverlayPosition(signalState, guiObject): UDim2 -- 1 equivalent call inferred from this helper
	local v = if guiObject:IsA("GuiObject") then guiObject.AbsolutePosition else Vector2.zero
	local vector = signalState.AbsolutePosition - v

	return UDim2.fromOffset(vector.X, vector.Y)
end

local function BuildPillMenuPortal(props)
	local buildPillMenuPortalStore = GetBuildPillMenuPortalStore()
	local signalState = SignalsReact.useSignalState(buildPillMenuPortalStore.getPortalTarget)
	local guiObject = useOverlay()
	local styleSheet = useStyleSheet()
	local tokens = useTokens()
	local displayStore = Display.GetDisplayStore(false)
	local signalState2 = SignalsReact.useSignalState(displayStore.getDisplaySize)
	local signalState3 = SignalsReact.useSignalState(displayStore.getViewportSize)
	local ref = React.useRef(nil)
	local activePage, setActivePage = React.useState(nil)
	local isOpen, setIsOpen = React.useState(false)
	local sheet
	if props.sheet ~= nil and isSideSheet(signalState2, signalState3) then -- inferred equivalent call
		sheet = props.sheet
	end

	local callback = React.useCallback(function()
		local current = ref.current
		if signalState == nil or guiObject == nil or current == nil then
			return
		end

		current.Position = getOverlayPosition(signalState, guiObject) -- inferred equivalent call
	end, { signalState, guiObject })

	local callback2 = React.useCallback(function(current)
		ref.current = current
		callback()
	end, { callback })

	local onOpenPage = React.useCallback(function(page)
		if FFlagBuildPublishNavigationSheet and page == "publish" then
			setIsOpen(true)
			return
		end
		setActivePage({
			type = "overflow",
			page = page,
		})
	end, {})

	local onOpenAgentsPage = React.useCallback(function()
		setActivePage({ type = "agents" })
	end, {})

	local onOpenInvitePicker = React.useCallback(function()
		setActivePage({ type = "invitePicker" })
	end, {})

	local callback3 = React.useCallback(function()
		setActivePage({ type = "playtestManagement" })
	end, {})

	local onOpenCreatorCreditPage = React.useCallback(function()
		setActivePage({
			type = "creator-credit",
			entryContext = FFlagBuildExperienceAdsAndRobuxTelemetry and "pill_menu" or nil,
		})
	end, {})

	local onClose = React.useCallback(function()
		setActivePage(nil)
	end, {})

	local onOpenChat = React.useCallback(function(p: string)
		onClose()
		if props.onOpenChat ~= nil then
			props.onOpenChat(p)
		end
	end, { onClose, props.onOpenChat })

	local onClose2 = React.useCallback(function()
		setIsOpen(false)
	end, {})

	local navigateToSubPage = React.useCallback(function(screen: string, data)
		setActivePage({
			type = "screen",
			screen = screen,
			target = {
				universeId = data.universeId,
				placeId = data.placeId,
				sessionId = data.sessionId,
				isNewGameTarget = data.isNewGameTarget or false,
			},
		})
	end, {})

	React.useLayoutEffect(function()
		if sheet == nil then
			return
		end

		local clipsDescendants = sheet.ClipsDescendants

		sheet.ClipsDescendants = false

		return function()
			sheet.ClipsDescendants = clipsDescendants
		end
	end, { sheet })

	React.useLayoutEffect(
		function()
			if sheet ~= nil then
				return
			end
			if signalState == nil or guiObject == nil then
				return
			end

			callback()

			local absolutePositionChangedConnection = signalState:GetPropertyChangedSignal("AbsolutePosition")
				:Connect(callback)
			local absolutePositionChangedConnection2 = if guiObject:IsA("GuiObject")
				then guiObject:GetPropertyChangedSignal("AbsolutePosition"):Connect(callback)
				else nil

			return function()
				absolutePositionChangedConnection:Disconnect()
				if absolutePositionChangedConnection2 ~= nil then
					absolutePositionChangedConnection2:Disconnect()
				end
			end
		end,
		{
			sheet,
			signalState,
			guiObject,
			callback,
		}
	)

	if signalState == nil or guiObject == nil then
		return nil
	end

	local element = React.createElement(React.Fragment, nil, {
		StyleLink = React.createElement("StyleLink", { StyleSheet = styleSheet }),
		Container = React.createElement(View, {
			AnchorPoint = if sheet ~= nil then Vector2.new(1, 0) else signalState.AnchorPoint,
			Position = if sheet ~= nil then UDim2.fromOffset(-tokens.Padding.Large, 0) else nil,
			ref = if sheet == nil then callback2 else nil,
			ZIndex = 999,
			tag = "auto-xy",
			testId = "build-pill-menu-overlay-container",
		}, {
			Pill = React.createElement(BuildPillMenu, {
				target = props.target,
				testId = props.testId,
				onOpenPage = onOpenPage,
				onOpenInvitePicker = onOpenInvitePicker,
				onOpenPlaytestManagement = callback3,
				onOpenAgentsPage = onOpenAgentsPage,
				onOpenCreatorCreditPage = onOpenCreatorCreditPage,
			}),
		}),
	})

	return React.createElement(React.Fragment, nil, {
		Pill = ReactRoblox.createPortal(element, if sheet ~= nil then sheet else guiObject),
		Page = React.createElement(BuildPillMenuPageHost, {
			activePage = activePage,
			target = props.target,
			onClose = onClose,
			onOpenChat = onOpenChat,
			onInvitesSent = callback3,
			onOpenInvitePicker = onOpenInvitePicker,
		}),
		PublishSheet = if FFlagBuildPublishNavigationSheet
			then React.createElement(PublishSheetController, {
				isOpen = isOpen,
				target = props.target,
				onClose = onClose2,
				navigateToSubPage = navigateToSubPage,
				isCovered = if FFlagBuildPublishSheetReturnOnBack then activePage ~= nil else nil,
				showPreviewButton = false,
			})
			else nil,
	})
end

return React.memo(BuildPillMenuPortal)