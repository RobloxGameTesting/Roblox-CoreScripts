local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local GamePlayButton = require(parent.GamePlayButton)
local RoactServiceTags = require(parent.RoactServiceTags)
local SduiFeedContext = require(parent.SduiSharedUtilities).SduiFeedContext
local useTokens = Foundation.Hooks.useTokens
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local usePlayButtonContextualMessage = GamePlayButton.usePlayButtonContextualMessage
local usePlayButtonState = GamePlayButton.usePlayButtonState

local SduiCoreSystem = require(parent.SduiCoreSystem)

local Text = Foundation.Text
local View = Foundation.View

local function SduiPlayButtonContextualMessage(props)
	local roactService = useRoactService(RoactServiceTags.RoactNetworking)
	local tokens = useTokens()
	local sduiFeed = React.useContext(SduiFeedContext)
	local ref = React.useRef(nil)

	local playButtonState = usePlayButtonState(roactService, props.universeId, props.fetchDelayInSeconds)
	local playButtonContextualMessage = usePlayButtonContextualMessage(
		props.universeId,
		playButtonState.playButtonState,
		playButtonState.playabilityStatus
	)

	if playButtonContextualMessage == nil or playButtonContextualMessage == "" then
		return nil
	end

	return React.createElement(View, {
		tag = "size-full-0 auto-xy",
		LayoutOrder = props.layoutOrder,
	}, {
		Text = React.createElement(Text, {
			tag = "auto-xy text-body-medium text-wrap text-align-x-left",
			textStyle = tokens.Color.Content.Emphasis,
			Text = playButtonContextualMessage,
			ref = ref,
		}),
		ImpressionsDetector = React.createElement(GamePlayButton.PlayButtonContextualMessageImpressionsDetector, {
			containerRef = ref,
			universeId = props.universeId,
			playabilityStatus = playButtonState.playabilityStatus,
			contextualMessage = playButtonContextualMessage,
			pageContext = props.sduiContext and props.sduiContext.appPage or "",
			scrollViewPositionChangedSignal = sduiFeed and sduiFeed.scrollViewPositionChangedSignal,
		}),
	})
end

return React.memo(SduiPlayButtonContextualMessage)