local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local IconSize = Foundation.Enums.IconSize
local useTokens = Foundation.Hooks.useTokens

local function IconTextTileContent(props)
	local testId = props.testId or "IconTextTileContent"
	local captionSmall = useTokens().Typography.CaptionSmall

	return React.createElement(View, {
		tag = "col flex-y-between size-full padding-small",
		testId = testId,
	}, {
		Icon = React.createElement(Icon, {
			LayoutOrder = 1,
			name = props.iconName,
			size = IconSize.Small,
			testId = `{testId}.Icon`,
		}),
		TextRow = React.createElement(View, {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, math.ceil(2 * captionSmall.FontSize * captionSmall.LineHeight)),
			tag = "row",
		}, {
			Text = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.text,
				tag = "fill size-0-full text-caption-small text-wrap text-align-x-left text-align-y-bottom text-truncate-end content-emphasis",
				testId = `{testId}.Text`,
			}),
			Suffix = if props.suffix ~= nil
				then React.createElement(Text, {
					LayoutOrder = 2,
					Text = props.suffix,
					tag = "size-0-full auto-x text-caption-small text-align-y-bottom content-emphasis",
					testId = `{testId}.Suffix`,
				})
				else nil,
		}),
	})
end

return IconTextTileContent