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

local function section(p: string, layoutOrder: number, children) -- 3 equivalent calls inferred from this helper
	return React.createElement(Item, {
		id = p,
		text = p,
		isExpanded = true,
		LayoutOrder = layoutOrder,
	}, children)
end

local function InputInspectionContent(props)
	local inspectionDisplay = InputDebugUtils.buildInspectionDisplay(props.keys, props.mice, props.gamepads)

	return React.createElement(Root, nil, {
		Keyboard = section("Keyboard State", 1, { -- inferred equivalent call
			Body = React.createElement(
				View,
				{ tag = "col gap-small size-full-0 auto-y" },
				{
					KeysPressed = React.createElement(Text, {
						Text = inspectionDisplay.keysPressed,
						tag = "size-full-0 auto-y text-label-medium text-align-x-left content-emphasis",
						LayoutOrder = 1,
					}),
					KeyTable = React.createElement(InputDebugTable, {
						headers = inspectionDisplay.keyHeaders,
						cellWidths = InputDebugConstants.KeyCellWidths,
						rows = inspectionDisplay.keyRows,
						emptyText = inspectionDisplay.keyEmptyText,
						layoutOrder = 2,
					}),
				}
			),
		}),
		Mouse = section("Mouse State", 2, { -- inferred equivalent call
			MouseTable = React.createElement(InputDebugTable, {
				headers = inspectionDisplay.mouseHeaders,
				cellWidths = InputDebugConstants.MouseCellWidths,
				rows = inspectionDisplay.mouseRows,
				emptyText = inspectionDisplay.miceEmptyText,
			}),
		}),
		Gamepad = section("Gamepad State", 3, { -- inferred equivalent call
			GamepadTable = React.createElement(InputDebugTable, {
				headers = inspectionDisplay.gamepadHeaders,
				cellWidths = InputDebugConstants.GamepadCellWidths,
				rows = inspectionDisplay.gamepadRows,
				emptyText = inspectionDisplay.gamepadsEmptyText,
			}),
		}),
	})
end

return InputInspectionContent