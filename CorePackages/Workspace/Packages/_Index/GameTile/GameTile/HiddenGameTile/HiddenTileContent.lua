local GuiService = game:GetService("GuiService")

local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent

local Display = require(parent.Display)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local Responsive = require(parent.Responsive)
local RoactServiceTags = require(parent.RoactServiceTags)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Button = Foundation.Button
local ButtonVariant = Foundation.Enums.ButtonVariant
local InputSize = Foundation.Enums.InputSize
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local useLocalization = Localization.Hooks.useLocalization
local useFocusGuiObject = ReactFocusNavigation.useFocusGuiObject
local RoactNetworking = RoactServiceTags.RoactNetworking
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useRoactService = RobloxAppHooks.useRoactService

local getGameTileHiddenStore = require(GameTile.HiddenGameTile.getGameTileHiddenStore)
local undoGameNotInterested = require(GameTile.undoGameNotInterested)

local FFlagLuaAppNotInterestedTileFeedbackButton = SharedFlags.FFlagLuaAppNotInterestedTileFeedbackButton
local FFlagLuaAppNotInterestedMobileSnackbar = SharedFlags.FFlagLuaAppNotInterestedMobileSnackbar

local function HiddenTileContent(props)
	local dispatch = useDispatch()
	local ref = React.useRef(nil)
	local tokens = useTokens()
	local focusGuiObject = useFocusGuiObject()
	local networking = useRoactService(RoactNetworking)
	local signalState
	if FFlagLuaAppNotInterestedMobileSnackbar then
		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				local viewportSize = Display.GetDisplayStore(p).getViewportSize(p)
				local preferredInputType = Responsive.GetInputModeStore(p).getPreferredInputType(p)
				return Responsive.getIsCompactTouch(viewportSize, preferredInputType)
			end)
		end, {})

		signalState = SignalsReact.useSignalState(computed)
	end
	local localization = useLocalization({
		undoLabel = "Feature.GameDetails.Action.Undo",
		hiddenTileMessage = "Feature.GameDetails.Message.SuggestLessOften",
		giveFeedbackLabel = FFlagLuaAppNotInterestedTileFeedbackButton and "Feature.GameDetails.Action.GiveFeedback"
			or nil,
	})

	local signalState2
	local onActivated
	if FFlagLuaAppNotInterestedTileFeedbackButton then
		local computed = React.useMemo(function()
			local getFeedbackOpeners = getGameTileHiddenStore(props.collectionId or "").getFeedbackOpeners
			return Signals.createComputed(function(p)
				return getFeedbackOpeners(p)[props.universeId] ~= nil
			end)
		end, { props.collectionId, props.universeId })
		signalState2 = SignalsReact.useSignalState(computed)

		onActivated = React.useCallback(function()
			local feedbackOpener = getGameTileHiddenStore(props.collectionId or "").getFeedbackOpeners(false)[props.universeId]
			if feedbackOpener then
				feedbackOpener()
			end
		end, { props.collectionId, props.universeId })
	end

	local onActivated2 = React.useCallback(
		function()
			local function onOptimisticUnhide()
				if GuiService.SelectedCoreObject == ref.current then
					task.delay(0, function()
						if props.parentRef then
							focusGuiObject(props.parentRef.current)
						end
					end)
				end
			end

			undoGameNotInterested({
				appPage = props.appPage,
				collectionId = props.collectionId,
				dispatch = dispatch,
				isSponsored = props.isSponsored,
				networking = networking,
				onOptimisticUnhide = onOptimisticUnhide,
				setGameHidden = props.setGameHidden,
				universeId = props.universeId,
			})
		end,
		{
			networking,
			focusGuiObject,
			props.setGameHidden,
			props.universeId,
			props.collectionId,
			props.appPage,
			props.parentRef,
			dispatch,
			props.isSponsored,
		}
	)

	return React.createElement(
		View,
		{ tag = "size-full gap-small col align-x-center align-y-center bg-surface-100 radius-medium padding-medium" },
		{
			Message = if FFlagLuaAppNotInterestedMobileSnackbar and signalState
				then nil
				else React.createElement(Text, {
					AutomaticSize = Enum.AutomaticSize.Y,
					fontStyle = tokens.Typography.BodySmall,
					LayoutOrder = 1,
					Size = UDim2.fromScale(1, 0),
					Text = localization.hiddenTileMessage,
					textStyle = tokens.Color.Content.Default,
					TextWrapped = true,
				}),

			UndoButton = React.createElement(Button, {
				LayoutOrder = 2,
				onActivated = onActivated2,
				size = InputSize.XSmall,
				text = localization.undoLabel,
				variant = ButtonVariant.Standard,
				ref = ref,
				testId = `--game-tile-hidden-undo-{props.universeId}`,
			}),

			GiveFeedbackButton = if FFlagLuaAppNotInterestedTileFeedbackButton and signalState2
				then React.createElement(Button, {
					LayoutOrder = 3,
					onActivated = onActivated,
					size = InputSize.XSmall,
					text = localization.giveFeedbackLabel,
					variant = ButtonVariant.Standard,
					testId = `--game-tile-hidden-give-feedback-{props.universeId}`,
				})
				else nil,
		}
	)
end

return React.memo(HiddenTileContent)