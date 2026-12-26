local CorePackages = game:GetService("CorePackages")
local Foundation = require(CorePackages.Packages.Foundation)
local React = require(CorePackages.Packages.React)

local InputDebugTable = require(script.Parent.InputDebugTable)
local InputDebugUtils = require(script.Parent.InputDebugUtils)

local InputDebugConstants = require(script.Parent.InputDebugConstants)

local Root = Foundation.Accordion.Root
local Item = Foundation.Accordion.Item
local Text = Foundation.Text
local View = Foundation.View

local function InputEnumerationContent(props)
	local enumerationDisplay = InputDebugUtils.buildEnumerationDisplay(props.devices)

	local children = {}
	for layoutOrder, section in ipairs(enumerationDisplay.sections) do
		children[section.title] = React.createElement(Item, {
			id = section.title,
			text = string.format("%s (%d)", section.title, #section.devices),
			isExpanded = true,
			LayoutOrder = layoutOrder,
		}, {
			Table = React.createElement(InputDebugTable, {
				headers = section.headers,
				cellWidths = if section.showUsage
					then InputDebugConstants.OtherDeviceCellWidths
					else InputDebugConstants.DeviceCellWidths,
				rows = section.rows,
				emptyText = section.emptyText,
			}),
		})
	end

	return React.createElement(
		View,
		{ tag = "col gap-small size-full-0 auto-y" },
		{
			Header = React.createElement(Text, {
				Text = enumerationDisplay.header,
				tag = "size-full-0 auto-y text-title-medium text-align-x-left content-emphasis",
				LayoutOrder = 1,
			}),
			Sections = React.createElement(Root, { LayoutOrder = 2 }, children),
		}
	)
end

return InputEnumerationContent