local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local RoactUtils = require(parent.RoactUtils)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local getTestId = RoactUtils.getTestId
local FFlagLuaAppAddTestIdsForArrow = require(parent.SharedFlags).FFlagLuaAppAddTestIdsForArrow

local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppLinking = require(parent.RoactServiceTags).AppLinking

local CentralOverlay = require(parent.CentralOverlay)
local SetCentralOverlay = CentralOverlay.Actions.SetCentralOverlay
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local CentralOverlayType = require(parent.RobloxAppEnums).CentralOverlayType

local DiscoveryUtils = require(parent.DiscoveryUtils)
local extractAndStyleRichTextLinks = DiscoveryUtils.extractAndStyleRichTextLinks

local function PlayButtonUpsellBody(props)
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

	return React.createElement("TextButton", {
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
		[React.Tag] = if FFlagLuaAppAddTestIdsForArrow then getTestId("play-button-upsell-dialog-body") else nil,
	})
end

return PlayButtonUpsellBody