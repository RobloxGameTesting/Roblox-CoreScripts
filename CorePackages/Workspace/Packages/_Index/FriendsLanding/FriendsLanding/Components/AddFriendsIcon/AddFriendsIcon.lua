local FriendsLanding = script:FindFirstAncestor("FriendsLanding")
local dependencies = require(FriendsLanding.dependencies)
local React = dependencies.React
local UIBlox = dependencies.UIBlox
local TextKeys = require(FriendsLanding.Common.TextKeys)

local IconButton = UIBlox.App.Button.IconButton
local Images = UIBlox.App.ImageSet.Images
local Badge = UIBlox.App.Indicator.Badge
local Tooltip = UIBlox.App.Dialog.Tooltip

local Dash = dependencies.Dash
local useState = React.useState
local useLocalization = dependencies.Hooks.useLocalization
local getDeepValue = dependencies.SocialLibraries.Dictionary.getDeepValue

local v = {
	layoutOrder = 0,
	friendRequestCount = 0,
	onActivated = Dash.noop,
	showTooltip = false,
}

return function(p)
	local joined = Dash.join(v, p)

	local state, setState = useState(240)
	local function fn(instance)
		if instance and instance:FindFirstChild("CallToActionTooltip", true) then
			setState(
				getDeepValue(instance, "CallToActionTooltip.TooltipContainer.AbsoluteSize.X") or 240
			)
		end
	end
	local localization = useLocalization({ tooltipMessage = TextKeys.NO_FRIENDS_TOOLTIP })

	return React.createElement(IconButton, {
		size = UDim2.fromOffset(0, 0),
		icon = Images["icons/actions/friends/friendAdd"],
		position = joined.position,
		anchorPoint = Vector2.new(1, 0.5),
		layoutOrder = joined.layoutOrder,
		onActivated = joined.onActivated,
	}, {
		ImagesContainer = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			[React.Change.AbsoluteSize] = fn,
		}, {
			FriendRequestsBadge = joined.friendRequestCount > 0 and React.createElement(Badge, {
				position = UDim2.new(0.5, 0, 0.5, 0),
				anchorPoint = Vector2.new(0, 1),
				value = joined.friendRequestCount,
			}),
			CallToActionTooltip = joined.showTooltip and React.createElement(Tooltip, {
				position = UDim2.new(0, 42.5 - state, 0, 36),
				triggerPosition = Vector2.new(0, 0),
				triggerSize = Vector2.new(36, 0),
				bodyText = localization.tooltipMessage,
				forceClickTriggerPoint = true,
				isDirectChild = true,
			}),
		}),
	})
end