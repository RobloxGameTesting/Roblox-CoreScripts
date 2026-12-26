local GuiService = game:GetService("GuiService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)

local Localization = require(parent.RobloxAppLocales).Localization
local LocalizationService = game:GetService("LocalizationService")
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local ChatBoxContextMenu = require(parent.ChatLineReporting).ChatBoxContextMenu
local Constants = require(parent.ChatLineReporting).Constants
local GetFFlagMemoizeChatReportingMenu = require(parent.SharedFlags).GetFFlagMemoizeChatReportingMenu
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local SignalsReact = require(parent.SignalsReact)

local Foundation = require(parent.Foundation)
local Icon = Foundation.Icon
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local View = Foundation.View

local getFFlagChatWindowUseCallbackOptimizations = require(ExpChat.Flags.getFFlagChatWindowUseCallbackOptimizations)
local defineFastFlag = game:DefineFastFlag("ExpChatTopBannerZIndexFix", false)

local GetFocusNavigationStore = require(ExpChat.Stores.GetFocusNavigationStore)
local focusNavigationStore = GetFocusNavigationStore(false)

local function fn(props)
	local ref = React.useRef(nil)
	local contextMenuOpen, setContextMenuOpen = React.useState(false)
	local localization = Localization.new(LocalizationService.RobloxLocaleId)

	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()
	local signalState = SignalsReact.useSignalState(focusNavigationStore.getChatInputBarFocused)

	local current = React.useCallback(function()
		props.onUnfocus()
		if signalState and ref.current then
			focusGuiObject(ref.current)
			GuiService.SelectedCoreObject = nil
		end
	end, {
		signalState,
		focusGuiObject,
		props.onUnfocus,
	})

	local ref2 = React.useRef(current)

	React.useEffect(function()
		ref2.current = current
	end, { current })

	React.useEffect(function()
		return function()
			if contextMenuOpen and ref2.current then
				ref2.current()
			end
		end
	end, { contextMenuOpen })

	React.useEffect(function()
		if signalState and contextMenuOpen then
			return function()
				setContextMenuOpen(false)
			end
		end
		return nil
	end, {
		signalState,
		contextMenuOpen,
	})

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, Constants.TopBannerSize),
		BackgroundTransparency = 1,
		ZIndex = if defineFastFlag then 2 else nil,
	}, {
		DotMenu = React.createElement(
			View,
			{
				Size = UDim2.new(0, Constants.IconButtonSize, 0, Constants.IconButtonSize),
				Position = UDim2.new(
					1,
					Constants.IconButtonPositionXOffset,
					0,
					Constants.IconButtonPositionYOffset
				),
				onActivated = if getFFlagChatWindowUseCallbackOptimizations()
					then React.useCallback(function()
						setContextMenuOpen(true)
						props.onFocus()
					end, { setContextMenuOpen, props.onFocus })
					else function()
						setContextMenuOpen(true)
						props.onFocus()
					end,
				tag = "auto-xy padding-small radius-medium align-x-center align-y-center",
				ref = ref,
			},
			React.createElement(Icon, {
				name = IconName.ThreeDotsHorizontal,
				size = IconSize.Large,
				style = { Transparency = props.iconTransparency },
			})
		),
		LocalizationProvider = React.createElement(LocalizationProvider, {
			localization = localization,
		}, {
			ContextMenu = if contextMenuOpen
				then React.createElement(ChatBoxContextMenu, {
					setContextMenuOpen = setContextMenuOpen,
					backgroundColor3 = props.backgroundColor3,
					backgroundTransparency = props.backgroundTransparency,
					getMessages = if GetFFlagMemoizeChatReportingMenu() then props.getMessages else nil,
					messages = if not GetFFlagMemoizeChatReportingMenu() then props.messages else nil,
				})
				else nil,
		}),
	})
end

return if GetFFlagMemoizeChatReportingMenu() then React.memo(fn) else fn