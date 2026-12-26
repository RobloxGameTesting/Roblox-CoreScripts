local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Sheet = Foundation.Sheet
local Text = Foundation.Text
local View = Foundation.View

local function ChatTextAttachmentPreviewSheet(props)
	local testId = props.testId or "ChatTextAttachmentPreviewSheet"
	local state, setState = React.useBinding(0)

	return React.createElement(Sheet.Root, {
		onClose = props.onClose,
		snapPoints = { 1 },
		testId = testId,
	}, {
		Header = React.createElement(Sheet.Header, { hasCloseAffordance = true }, {
			Title = if props.title ~= nil
				then React.createElement(Text, {
					LayoutOrder = 1,
					Text = props.title,
					tag = "shrink auto-xy text-heading-small text-wrap text-align-x-left content-emphasis",
					testId = `{testId}.Title`,
				})
				else nil,
		}),

		Content = React.createElement(Sheet.Content, nil, {
			BodyViewport = React.createElement(View, {
				LayoutOrder = 1,
				Size = state:map(function(value: number)
					return UDim2.new(1, 0, 0, math.ceil(value))
				end),
			}, {
				BodyLayout = React.createElement(View, { Size = UDim2.new(1, 0, 0, 100_000) }, {
					Body = React.createElement(Text, {
						onAbsoluteSizeChanged = function(guiObject)
							setState(guiObject.AbsoluteSize.Y)
						end,
						Text = props.text,
						tag = "size-full-0 auto-y padding-bottom-large text-body-medium text-wrap text-align-x-left content-default",
						testId = `{testId}.Body`,
					}),
				}),
			}),
		}),
	})
end

return ChatTextAttachmentPreviewSheet