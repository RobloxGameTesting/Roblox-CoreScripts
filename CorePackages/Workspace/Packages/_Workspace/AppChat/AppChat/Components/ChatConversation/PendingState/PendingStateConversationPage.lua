local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local types = require(AppChat.types)
local Cryo = require(parent.Cryo)
local React = require(parent.React)
local memo = React.memo
local useCallback = React.useCallback
local useEffect = React.useEffect
local useRef = React.useRef
local useState = React.useState

local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle

local ConversationExitType = require(AppChat.Analytics.Enums.ConversationExitType)

local PendingStateIndicator = require(script.Parent.PendingStateIndicator)
local PendingStateModalContainer = require(script.Parent.PendingStateModalContainer)

local v = {
	topBarHeight = 0,
	networkErrorText = "PLACEHOLDER There was a network error, please try again later",

	onConversationUnmount = function(_) end,
	navigateToToast = function(_) end,
	navigateBack = function() end,
	shouldShowPhoneVerificationUpsell = false,
	shouldShowIneligibleModal = false,
}

local function PendingStateConversationPage(p)
	local joined = Cryo.Dictionary.join(v, p)
	local style = useStyle()
	local joinedStyle = joined.style or style

	local state, setState = useState(0)
	local onHeightChanged = useCallback(function(p)
		setState(p)
	end, { setState })

	local showNetworkErrorToast = useCallback(function()
		joined.navigateToToast({
			toastProps = {
				toastContent = { toastTitle = joined.networkErrorText },
			},
		})
	end, { joined.navigateToToast, joined.networkErrorText })

	local ref = useRef(ConversationExitType.Default)

	local callback = useCallback(function(_, swipeDirection, p)
		if not joined.wideMode and swipeDirection == Enum.SwipeDirection.Right and p == 1 then
			ref.current = ConversationExitType.SwipedRight
			joined.navigateBack()
		end
	end, { joined.wideMode, joined.navigateBack })

	useEffect(function()
		return function()
			joined.onConversationUnmount(ref.current)

			ref.current = ConversationExitType.Default
		end
	end, {})

	return React.createElement("TextButton", {
		BackgroundColor3 = joinedStyle.Theme.BackgroundDefault.Color,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 1, 0),
		Transparency = joinedStyle.Tokens.Color.None.Transparency,
		Text = "",
		LayoutOrder = joined.layoutOrder,
		[React.Event.TouchSwipe] = callback,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		PendingStateIndicator = React.createElement(PendingStateIndicator, {
			layoutOrder = 1,
			size = UDim2.new(1, 0, 1, -state),
		}),
		ConversationBottomModal = React.createElement(PendingStateModalContainer, {
			conversationId = joined.conversationId,
			showNetworkErrorToast = showNetworkErrorToast,
			layoutOrder = 2,

			onHeightChanged = onHeightChanged,
		}),
	})
end

return memo(PendingStateConversationPage)