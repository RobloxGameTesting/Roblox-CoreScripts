local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)

local Button = Foundation.Button
local FoundationProvider = Foundation.FoundationProvider
local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local ColorMode = Foundation.Enums.ColorMode
local FillBehavior = Foundation.Enums.FillBehavior
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize

local MomentMediaTile = MomentsCommon.Media.MomentMediaTile
local useTokens = Foundation.Hooks.useTokens

local Constants = require(Moments.Constants)

local function renderMedia(media, cornerRadius: number)
	if media.kind == "thumbnail" then
		local clone = table.clone(media.mediaItem)
		clone.cornerRadius = cornerRadius
		return React.createElement(
			View,
			{ LayoutOrder = 1, tag = "size-1200-1200", testId = "moments-post-status-card-thumbnail" },
			{
				Tile = React.createElement(MomentMediaTile, {
					mediaItem = clone,
					isActive = false,
				}),
			}
		)
	end
	local isMomentsIcon = media.kind == "momentsIcon"
	local isModerated = SharedFlags.FFlagMomentsPostFeedbackListener and media.kind == "moderated"
	return React.createElement(
		View,
		{
			LayoutOrder = 1,
			tag = "row align-x-center align-y-center size-1200-1200 radius-small bg-shift-200",
			testId = isMomentsIcon and "moments-post-status-card-moments-icon"
				or isModerated and "moments-post-status-card-moderated"
				or "moments-post-status-card-unavailable",
		},
		{
			Icon = React.createElement(Icon, {
				name = if isMomentsIcon then BuilderIcons.Icon.Moments
					elseif isModerated then BuilderIcons.Icon.TriangleExclamation
					else BuilderIcons.Icon.ArrowSpinClockwiseDashed,
				size = IconSize.Large,
			}),
		}
	)
end

local function PostStatusCardView(props)
	local tokens = useTokens()

	local distance, setDistance = React.useBinding(400)
	local callback = React.useCallback(function(guiObject)
		setDistance(guiObject.AbsoluteSize.Y)
	end, {})
	local position = if props.shown ~= nil
		then React.joinBindings({ shown = props.shown, distance = distance }):map(function(value)
			return UDim2.fromOffset(0, (value.shown - 1) * value.distance)
		end)
		else UDim2.new()

	local children = {}
	for layoutOrder, action in props.actions do
		children[`Action{layoutOrder}`] = React.createElement(Button, {
			LayoutOrder = layoutOrder,
			text = action.text,
			variant = action.variant,
			size = InputSize.Small,
			fillBehavior = FillBehavior.Fill,
			onActivated = action.onActivated,
			testId = `moments-post-status-card-action-{layoutOrder}`,
		})
	end

	return React.createElement(View, {
		tag = "position-top-center anchor-top-center size-full-0 auto-y",
		ZIndex = Constants.ZIndex.PostStatusCard,
	}, {
		Slide = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = position,
			[React.Change.AbsoluteSize] = callback,
		}, {
			Inset = React.createElement(View, {
				tag = "col align-x-center size-full-0 auto-y",
				padding = {
					top = UDim.new(0, props.topInset),
					left = UDim.new(0, props.leftInset + tokens.Padding.XLarge),
					right = UDim.new(0, props.rightInset + tokens.Padding.XLarge),
				},
			}, {
				DarkScope = React.createElement(FoundationProvider, { colorMode = ColorMode.Dark }, {
					Card = React.createElement(View, {
						tag = "row align-y-top gap-large size-full-0 auto-y padding-large radius-medium bg-surface-100",
						sizeConstraint = { MaxSize = Vector2.new(480, math.huge) },
						testId = "moments-post-status-card",
					}, {
						Media = if props.media ~= nil then renderMedia(props.media, tokens.Radius.Small) else nil,
						Content = React.createElement(
							View,
							{ LayoutOrder = 2, tag = "col grow gap-xxsmall auto-y" },
							{
								Title = React.createElement(Text, {
									LayoutOrder = 1,
									tag = "size-full-0 auto-y text-title-medium text-align-x-left text-truncate-end content-emphasis",
									Text = props.title,
								}),
								Body = React.createElement(Text, {
									LayoutOrder = 2,
									tag = "size-full-0 auto-y text-body-medium text-wrap text-align-x-left content-default",
									Text = props.body,
								}),
								Actions = if #props.actions > 0
									then React.createElement(
										View,
										{ LayoutOrder = 3, tag = "row gap-small size-full-0 auto-y padding-top-medium" },
										children
									)
									else nil,
							}
						),
					}),
				}),
			}),
		}),
	})
end

return PostStatusCardView