local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Image = Foundation.Image
local Sheet = Foundation.Sheet
local View = Foundation.View

local function ChatImageAttachmentPreviewSheet(props)
	local testId = props.testId or "ChatImageAttachmentPreviewSheet"
	local aspectRatio = props.aspectRatio or 1
	local state, setState = React.useBinding(0)

	return React.createElement(Sheet.Root, {
		onClose = props.onClose,
		snapPoints = { 1 },
		testId = testId,
	}, {
		Header = React.createElement(Sheet.Header, { hasCloseAffordance = true }),
		Content = React.createElement(Sheet.Content, nil, {
			ImageViewport = React.createElement(View, {
				LayoutOrder = 1,
				onAbsoluteSizeChanged = function(guiObject)
					setState(guiObject.AbsoluteSize.X)
				end,
				tag = "size-full-0 auto-y padding-bottom-large",
			}, {
				Image = React.createElement(Image, {
					ImageContent = props.image,
					ScaleType = Enum.ScaleType.Fit,
					Size = state:map(function(value: number)
						return UDim2.new(1, 0, 0, math.round(value / aspectRatio))
					end),
					tag = "radius-medium",
					testId = `{testId}.Image`,
				}),
			}),
		}),
	})
end

return ChatImageAttachmentPreviewSheet