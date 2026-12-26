local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens

local function toPresentedOutcome(assetFetchStatus): string -- 1 equivalent call inferred from this helper
	if assetFetchStatus == Enum.AssetFetchStatus.Success then
		return "Success"
	elseif assetFetchStatus == Enum.AssetFetchStatus.TimedOut then
		return "TimedOut"
	end
	return "Failure"
end

local function RatingBadgeView(props)
	local tokens = useTokens()
	local content = props.content
	local icon = content.icon
	local onPresented = props.onPresented

	local onLoaded = React.useCallback(function(assetFetchStatus)
		if onPresented then
			onPresented(toPresentedOutcome(assetFetchStatus)) -- inferred equivalent call
		end
	end, { onPresented })

	local flag = icon ~= nil
	React.useEffect(function()
		if not flag and onPresented then
			onPresented("NoIcon")
		end
	end, { flag, onPresented })

	local isCard = props.variant == "Card"
	local hidden = props.hidden == true
	local fade = props.fade

	local function styleFor(p) -- 4 equivalent calls inferred from this helper
		if hidden then
			return tokens.Color.None
		elseif not fade then
			return nil
		end
		return fade:map(function(value: number)
			local transparency = if p and p.Transparency then p.Transparency else 0
			return { Color3 = if p then p.Color3 else nil, Transparency = transparency + (1 - transparency) * value }
		end)
	end
	local size_ = if props.compact then tokens.Size.Size_850 else tokens.Size.Size_1600
	local vector2 = Vector2.new(tokens.Size.Size_1000 * 7, math.huge)

	return React.createElement(View, {
		tag = {
			["row align-y-center gap-medium auto-xy"] = true,
			["padding-large"] = isCard,
			["radius-large bg-surface-0"] = isCard and not hidden,
		},
		LayoutOrder = props.LayoutOrder,
		AnchorPoint = props.AnchorPoint,
		Position = props.Position,
		backgroundStyle = if isCard and not hidden then styleFor(tokens.Color.Surface.Surface_0) else nil, -- inferred equivalent call
		ref = props.rootRef,
		testId = "rating-badge",
	}, {
		Icon = if icon
			then React.createElement(Image, {
				Image = icon.image,
				ScaleType = Enum.ScaleType.Fit,
				Size = UDim2.fromOffset(size_ * icon.aspectRatio, size_),
				imageStyle = styleFor(nil), -- inferred equivalent call
				onLoaded = onLoaded,
				LayoutOrder = 1,
				testId = "rating-badge-icon",
			})
			else nil,

		TextColumn = React.createElement(
			View,
			{ tag = "col auto-xy", LayoutOrder = 2 },
			{
				Title = React.createElement(Text, {
					tag = {
						["auto-xy text-title-small text-wrap text-align-x-left"] = true,
						["content-emphasis"] = not hidden,
					},
					Text = content.title,
					textStyle = styleFor(tokens.Color.Content.Emphasis), -- inferred equivalent call
					sizeConstraint = { MaxSize = vector2 },
					LayoutOrder = 1,
				}),
				Description = if content.description
					then React.createElement(Text, {
						tag = {
							["auto-xy text-body-small text-wrap text-align-x-left"] = true,
							["content-muted"] = not hidden,
						},
						Text = content.description,
						textStyle = styleFor(tokens.Color.Content.Muted), -- inferred equivalent call
						sizeConstraint = { MaxSize = vector2 },
						LayoutOrder = 2,
					})
					else nil,
			}
		),
	})
end

return React.memo(RatingBadgeView)