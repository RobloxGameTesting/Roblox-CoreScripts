local InterventionShared = script:FindFirstAncestor("InterventionShared")
local parent = InterventionShared.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton
local View = Foundation.View
local useTokens = Foundation.Hooks.useTokens

local function InterventionDialogLoadingSkeleton()
	local tokens = useTokens()

	return React.createElement(
		View,
		{ tag = "col gap-medium size-full-0 auto-y margin-top-small", testId = "intervention-dialog-loading-skeleton" },
		{
			Heading = React.createElement(Skeleton, {
				Size = UDim2.new(0.6, 0, 0, tokens.Size.Size_1100),
				radius = Radius.Medium,
				LayoutOrder = 1,
			}),

			Body = React.createElement(Skeleton, {
				Size = UDim2.new(1, 0, 0, tokens.Size.Size_3000),
				radius = Radius.Medium,
				LayoutOrder = 2,
			}),

			Actions = React.createElement(Skeleton, {
				Size = UDim2.new(1, 0, 0, tokens.Size.Size_800),
				radius = Radius.Medium,
				LayoutOrder = 3,
			}),
		}
	)
end

return React.memo(InterventionDialogLoadingSkeleton)