local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local React = require(parent.React)

local Logger = require(Foundation.Utility.Logger)

local Button = require(Foundation.Components.Button)
local Image = require(Foundation.Components.Image)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local useCursor = require(Foundation.Providers.Cursor.useCursor)
local useScaledValue = require(Foundation.Utility.useScaledValue)
local useTokens = require(Foundation.Providers.Style.useTokens)
local withCommonProps = require(Foundation.Utility.withCommonProps)
local withDefaults = require(Foundation.Utility.withDefaults)

local ButtonVariant = require(Foundation.Enums.ButtonVariant)
local FillBehavior = require(Foundation.Enums.FillBehavior)
local InputSize = require(Foundation.Enums.InputSize)

local v = { testId = "--foundation-toast" }

local function Toast(text, ref)
	local result = withDefaults(text, v)
	local tokens = useTokens()
	local selectionImageObject = useCursor({
		radius = UDim.new(0, tokens.Radius.Medium),
		offset = tokens.Size.Size_200,
		borderWidth = tokens.Stroke.Thicker,
	})

	local actions = result.actions
	local children = React.useMemo(function()
		local children = {}
		if actions then
			for i, action in actions do
				if i > 2 then
					Logger:warning(`Toast only supports up to {2} actions`)
					break
				end

				local v = {
					LayoutOrder = #actions - i,
					size = InputSize.Medium,
					fillBehavior = FillBehavior.Fill,
				}
				local props = Dash.union(action, v)
				children["ToastButton" .. i] = React.createElement(Button, props)
			end
		end
		return children
	end, { actions })

	local v2 = result.icon and result.icon ~= ""
	local v3 = result.title and result.title ~= ""
	local v4 = result.text and result.text ~= ""

	local width = result.width or UDim.new(0, useScaledValue(400))

	return React.createElement(
		View,
		withCommonProps(result, {
			Size = UDim2.new(width, UDim.new()),
			Position = UDim2.fromScale(0.5, 0.1),
			selection = {
				Selectable = false,

				SelectionImageObject = selectionImageObject,
			},
			tag = "row gap-small auto-y padding-medium radius-medium bg-over-media-0",
			ref = ref,
		}),
		{
			Media = if v2
				then React.createElement(Image, {
					LayoutOrder = 1,
					Image = result.icon,
					tag = "size-1200-1200",
					testId = `{result.testId}--media`,
				})
				else nil,

			Content = React.createElement(View, {
				LayoutOrder = 2,
				tag = {
					["fill self-center auto-y"] = true,
					["col gap-xxsmall"] = v3 or v4,
				},
				testId = `{result.testId}--content`,
			}, {
				Header = if v3
					then React.createElement(Text, {
						LayoutOrder = 1,
						Text = result.title,
						tag = "size-full-0 auto-y text-title-small text-align-x-left text-truncate-end content-emphasis",
						testId = `{result.testId}--header`,
					})
					else nil,

				Body = if v4
					then React.createElement(Text, {
						LayoutOrder = 2,
						Text = result.text,
						tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left content-default",
						testId = `{result.testId}--body`,
					})
					else nil,

				Actions = if actions and #actions > 0
					then React.createElement(View, {
						LayoutOrder = 3,
						tag = {
							["row gap-small size-full-0 auto-y"] = true,
							["padding-top-small"] = v3 or v4,
						},
						testId = `{result.testId}--actions`,
					}, children)
					else nil,
			}),
		}
	)
end

return React.memo(React.forwardRef(Toast))