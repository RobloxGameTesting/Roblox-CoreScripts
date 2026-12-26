local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local PlayButtonUpsellBody = require(GamePlayButton.PlayButtonUpsellBody)

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Dialog = Foundation.Dialog
local DialogSize = Foundation.Enums.DialogSize
local ButtonVariant = Foundation.Enums.ButtonVariant
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppLinking = require(parent.RoactServiceTags).AppLinking

local CentralOverlay = require(parent.CentralOverlay)
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType

local DiscoveryUtils = require(parent.DiscoveryUtils)
local extractAndStyleRichTextLinks = DiscoveryUtils.extractAndStyleRichTextLinks

local FFlagEnablePlayButtonWizardVPCPrologue = require(GamePlayButton.Flags.FFlagEnablePlayButtonWizardVPCPrologue)
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow
local getTestId = RoactUtils.getTestId

local function PlayButtonUpsellDialog(props)
	local tokens = useTokens()
	local dispatch = useDispatch()
	local roactService = useRoactService(AppLinking)

	local result = React.useMemo(function()
		local v, styledText = extractAndStyleRichTextLinks(props.bodyText)

		return {
			link = if #v > 0 then v[1] else nil,
			styledText = styledText,
		}
	end, { props.bodyText })

	local callback = React.useCallback(function()
		if not result.link then
			return
		end

		props.onCloseModal()

		dispatch(SetCentralOverlay(CentralOverlayType.LeaveRobloxAlert, {
			continueFunc = function()
				roactService:openURL(result.link)
				dispatch(CloseCentralOverlay())
			end,
		}))
	end, { props.onCloseModal, result.link, dispatch, roactService })

	return React.createElement(Dialog.Root, {
		size = DialogSize.Medium,
		hasBackdrop = false,
		onClose = props.onCloseModal,
	}, {
		Title = React.createElement(Dialog.Title, {
			LayoutOrder = 1,
			text = props.titleText,
			testId = FFlagLuaAppAddTestIdsForArrow and "--play-button-upsell-dialog-title" or nil,
		}),

		Content = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 2 },
			{
				BodyText = if FFlagEnablePlayButtonWizardVPCPrologue
					then React.createElement(PlayButtonUpsellBody, {
						bodyText = props.bodyText,
						onCloseModal = props.onCloseModal,
					})
					else React.createElement("TextButton", {
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						RichText = true,
						Size = UDim2.new(1, 0, 0, 0),
						Text = result.styledText,
						TextSize = tokens.Typography.BodyLarge.FontSize,
						FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
						TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextColor3 = tokens.Color.Content.Emphasis.Color3,
						Active = result.link ~= nil,
						Selectable = result.link ~= nil,
						[React.Event.Activated] = if result.link then callback else nil,
						[React.Tag] =
							if FFlagLuaAppAddTestIdsForArrow then getTestId("play-button-upsell-dialog-body") else nil,
					}),
			}
		),

		Actions = React.createElement(Dialog.Actions, {
			LayoutOrder = 3,
			actions = {
				{
					text = props.cancelButtonText,
					variant = ButtonVariant.Standard,
					onActivated = props.onCancelButtonClick,
				},
				{
					text = props.actionButtonText,
					variant = ButtonVariant.Emphasis,
					onActivated = props.onActionButtonClick,
				},
			},
		}),
	})
end

return PlayButtonUpsellDialog