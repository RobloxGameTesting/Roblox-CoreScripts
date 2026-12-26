local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Cryo = require(CorePackages.Packages.Cryo)
local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)
local SignalsReact = require(CorePackages.Packages.SignalsReact)

local CoreScriptsRoactCommon = require(CorePackages.Workspace.Packages.CoreScriptsRoactCommon)
local Responsive = require(CorePackages.Workspace.Packages.Responsive)
local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)

local parent = script.Parent.Parent.Parent
local ReactPageSignal = require(parent.ReactPageSignal)
local TraversalLeaveConfirmation = require(script.Parent.TraversalLeaveConfirmation)

local getRbxThumb = Foundation.Utility.getRbxThumb
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local ThumbnailType = Foundation.Enums.ThumbnailType
local View = Foundation.View

local Traversal = CoreScriptsRoactCommon.Traversal
local default = Traversal.LocalTraversalHistory.default
local GetInputModeStore = Responsive.GetInputModeStore
local Input = Responsive.Input
local Constants = Traversal.Constants
local HistoryPage = Traversal.HistoryPage
local useHistoryItems = Traversal.useHistoryItems
local FIntMaximumTraversalHistoryItemsFetch = Traversal.Flags.FIntMaximumTraversalHistoryItemsFetch
local FFlagTraversalExpPagePaddingFixes = Traversal.Flags.FFlagTraversalExpPagePaddingFixes
local FFlagIntegrateTraversalHistoryInSideSheet = SharedFlags.FFlagIntegrateTraversalHistoryInSideSheet

local function TraversalHistoryPage(_, p)
	local ref = React.useRef(nil)
	React.useImperativeHandle(p, function()
		return ref.current
	end, {})
	local state, setState = React.useState(FIntMaximumTraversalHistoryItemsFetch)
	local historyItems = useHistoryItems(state)
	local universeId, setUniverseId = React.useState(Constants.NO_UNIVERSE_ID)
	local signalState = SignalsReact.useSignalState(ReactPageSignal)
	React.useEffect(function()
		local lastInputType = UserInputService:GetLastInputType()
		local lastInputType2 = GetInputModeStore().getLastInputType()
		local isDirectional = lastInputType2 == Input.Directional
			or lastInputType2 == Input.Pointer and lastInputType == Enum.UserInputType.Keyboard
		if isDirectional and ref.current then
			GuiService.SelectedCoreObject = ref.current
		end
	end, {})

	local onCardItemActivated = React.useCallback(function(p: number)
		setUniverseId(p)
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

	local mapped = React.useMemo(function()
		local mapped = Cryo.List.map(historyItems, function(historyItem)
			return {
				placeId = historyItem.placeId,
				universeId = historyItem.universeId,
				name = historyItem.name,
				image = getRbxThumb(ThumbnailType.GameIcon, historyItem.universeId, ThumbnailSize.Medium),
				rating = historyItem.rating,
			}
		end)
		return mapped
	end, { historyItems })

	local onLoadMoreHistory = React.useCallback(function(x: number)
		if state >= #default:getUniverseHistory() then
			return
		end
		setState(state + x)
	end, { state })

	return next(mapped) ~= nil and React.createElement(View, {
		tag = "size-full "
			.. (
				FFlagIntegrateTraversalHistoryInSideSheet and ""
				or FFlagTraversalExpPagePaddingFixes and "padding-top-medium"
				or "padding-large"
			),
	}, {
		HistoryPage = React.createElement(HistoryPage, {
			historyItems = mapped,
			onHistoryClose = function()
				signalState.setCurrentReactPage(nil)
			end,
			onCardItemActivated = onCardItemActivated,
			onLoadMoreHistory = onLoadMoreHistory,
			ref = ref,
		}),
	}, {
		Dialog = React.createElement(TraversalLeaveConfirmation, {
			isDialogOpen = universeId > Constants.NO_UNIVERSE_ID,
			onCancel = callback,
			onClose = callback,
			universeId = universeId,
			source = "history_landing_page",
		}),
	})
end

return React.memo(React.forwardRef(TraversalHistoryPage))