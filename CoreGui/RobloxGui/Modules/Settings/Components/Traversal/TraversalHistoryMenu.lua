local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local CoreScriptsCommon = require(CorePackages.Workspace.Packages.CoreScriptsCommon)
local CoreScriptsRoactCommon = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)

local TraversalLeaveConfirmation = require(script.Parent.TraversalLeaveConfirmation)

local Package = script.Parent.Parent.Parent
local EnumReactPage = require(Package.EnumReactPage)
local ReactPageSignal = require(Package.ReactPageSignal)
local Utility = require(Package.Utility)

local View = Foundation.View
local ThumbnailType = Foundation.Enums.ThumbnailType
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local getRbxThumb = Foundation.Utility.getRbxThumb
local SettingsShowSignal = CoreScriptsCommon.SettingsShowSignal
local Traversal = CoreScriptsRoactCommon.Traversal
local default = Traversal.LocalTraversalHistory.default
local GetInputModeStore = Responsive.GetInputModeStore
local Input = Responsive.Input
local Constants = Traversal.Constants
local HistoryMenu = Traversal.HistoryMenu
local useHistoryItems = Traversal.useHistoryItems
local useTokens = Foundation.Hooks.useTokens
local FFlagAddTraversalHistoryReactMenuButtons = require(Package.Flags.FFlagAddTraversalHistoryReactMenuButtons)

local function historyToMenuItems(historyItems)
	local result = {}
	for _, historyItem in historyItems do
		table.insert(result, {
			universeId = historyItem.universeId,
			text = historyItem.name,
			icon = getRbxThumb(ThumbnailType.GameIcon, historyItem.universeId, ThumbnailSize.Small),
		})
	end
	return result
end

local function TraversalHistoryMenu(props, _)
	local ref = React.useRef(props.anchorParent)
	if FFlagAddTraversalHistoryReactMenuButtons and props.anchorRef then
		ref = props.anchorRef
	end
	local historyItems = useHistoryItems()
	local historyItems2 = React.useMemo(function()
		return historyToMenuItems(historyItems)
	end, { historyItems })

	local v = if props.idleButtonStateIsDown ~= nil
		then props.idleButtonStateIsDown
		else Constants.DEFAULT_CHEVRON_BUTTON_STATE
	local state, setState = React.useBinding(Enum.SelectionBehavior.Stop)
	local selectionGroup = React.useMemo(function()
		return {
			SelectionBehaviorUp = if v then state else Enum.SelectionBehavior.Stop,
			SelectionBehaviorDown = if not v then state else Enum.SelectionBehavior.Stop,
		}
	end, { v })
	local tokens = useTokens()
	local universeId, setUniverseId = React.useState(Constants.NO_UNIVERSE_ID)
	local signalState = SignalsReact.useSignalState(ReactPageSignal)
	local closeMenuConn = React.useCallback(function(callback)
		local v = {}
		v.onSettingsVisible = SettingsShowSignal:connect(function(flag)
			if not flag then
				callback()
			end
		end)
		if not FFlagAddTraversalHistoryReactMenuButtons or props.currentPageChangeSignal then
			v.onPageChanged = props.currentPageChangeSignal:connect(function()
				callback()
			end)
		else
			v.onPageChanged = nil
		end

		v.onNativeClose = GuiService.NativeClose:Connect(function()
			callback()
		end)

		return v
	end, { props.currentPageChangeSignal, SettingsShowSignal, GuiService.NativeClose })

	local onMenuItemSelected = React.useCallback(function(p: number)
		setUniverseId(p)
		setState(Enum.SelectionBehavior.Stop)
	end, { setUniverseId })

	local callback = React.useCallback(function()
		setUniverseId(Constants.NO_UNIVERSE_ID)
		local lastInputType = UserInputService:GetLastInputType()
		local lastInputType2 = GetInputModeStore().getLastInputType()
		local isDirectional = lastInputType2 == Input.Directional
			or lastInputType2 == Input.Pointer and lastInputType == Enum.UserInputType.Keyboard
		if isDirectional and ref.current then
			GuiService.SelectedCoreObject = ref.current
		end
	end, {})

	local onMenuToggled = React.useCallback(function(flag: boolean)
		if flag then
			setState(Enum.SelectionBehavior.Escape)
		else
			setState(Enum.SelectionBehavior.Stop)
		end
	end, {})

	local backgroundStyle = React.useMemo(function()
		if FFlagAddTraversalHistoryReactMenuButtons and props.isDarkOnDarkMode then
			return tokens.Color.Surface.Surface_0
		end
		return {
			Color3 = tokens.Color.Stroke.Default.Color3,
			Transparency = 0.33,
		}
	end, {})

	local paddingsmall = Utility:IsSmallTouchScreen()
	local historyButtonTags = React.useMemo(function()
		return {
			["padding-small"] = paddingsmall,
			["padding-medium"] = not paddingsmall,
		}
	end, { paddingsmall })

	local onHistorySelected = React.useCallback(function()
		signalState.setCurrentReactPage(EnumReactPage.TraversalHistory)
		setState(Enum.SelectionBehavior.Stop)
	end, { signalState })

	local hasUniverseHistory = React.useMemo(function()
		return #default:getUniverseHistory() > 0
	end, {})

	return hasUniverseHistory and React.createElement(View, {
		tag = "auto-xy row align-y-center size-0-full",
		selectionGroup = selectionGroup,
		ref = if FFlagAddTraversalHistoryReactMenuButtons and not props.anchorRef and not props.anchorParent
			then ref
			else nil,
	}, {
		DividerLeft = React.createElement(View, {
			Size = UDim2.new(0, tokens.Stroke.Thick, 1, 0),
			backgroundStyle = backgroundStyle,
		}),
		HistoryMenu = React.createElement(HistoryMenu, {
			historyButtonTags = historyButtonTags,
			historyItems = historyItems2,
			onHistorySelected = onHistorySelected,
			onMenuItemSelected = onMenuItemSelected,
			onMenuToggled = onMenuToggled,
			closeMenuConn = closeMenuConn,
			menuSide = props.menuSide,

			ref = ref,
		}),
	}, {
		Dialog = React.createElement(TraversalLeaveConfirmation, {
			isDialogOpen = universeId > Constants.NO_UNIVERSE_ID,
			onCancel = callback,
			onClose = callback,
			universeId = universeId,
			source = "history_dropdown",
		}),
	})
end

return React.memo(React.forwardRef(TraversalHistoryMenu))