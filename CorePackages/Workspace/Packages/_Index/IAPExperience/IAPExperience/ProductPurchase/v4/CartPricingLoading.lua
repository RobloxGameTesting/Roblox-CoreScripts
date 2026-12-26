local parent = script.Parent.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local Foundation = require(parent2.Foundation)
local Skeleton = Foundation.Skeleton
local View = Foundation.View
local Radius = Foundation.Enums.Radius

local function CartPricingLoading(props)
	if not props.isLoading then
		return nil
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder or 2,
		tag = "size-full-0 auto-y padding-xxsmall",
	}, {
		LoadingSkeleton = React.createElement(Skeleton, {
			Name = "CartPricingLoadingSkeleton",
			Size = UDim2.new(1, 0, 0, 44),
			radius = Radius.Circle,
		}),
	})
end

return CartPricingLoading