local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens

local slice = { center = Rect.new(35, 35, 37, 37) }

local function TileHoverShadow(props)
	local tokens = useTokens()
	local hoverPadding = props.hoverPadding or tokens.Padding.Medium
	local containmentPadding = props.containmentPadding or tokens.Padding.Small
	local xOffset = hoverPadding + 18
	local v = hoverPadding + 14
	local sum = hoverPadding + containmentPadding + tokens.Gap.XSmall

	local state, setState = React.useBinding(0)

	React.useEffect(function()
		local current = props.contentRef.current
		if not current then
			return
		end

		local function update() -- 1 equivalent call inferred from this helper
			local y = current.AbsoluteSize.Y
			setState(math.max(0, y - sum))
		end
		update() -- inferred equivalent call

		local absoluteSizeChangedConnection = current:GetPropertyChangedSignal("AbsoluteSize"):Connect(update)

		return function()
			absoluteSizeChangedConnection:Disconnect()
		end
	end, { props.contentRef, sum })

	return React.createElement(Image, {
		Position = state:map(function(value: number)
			return UDim2.new(0.5, 0, 0.5, value / 2 + 2)
		end),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = state:map(function(value: number)
			return UDim2.new(1, xOffset, 1, v + value)
		end),
		Image = "component_assets/dropshadow_56_8",
		imageStyle = {
			Color3 = tokens.Color.Common.Shadow.Color3,
			Transparency = math.min(1, tokens.Color.Common.Shadow.Transparency + 0.25),
		},
		slice = slice,
		ZIndex = -1,
	})
end

return React.memo(TileHoverShadow)