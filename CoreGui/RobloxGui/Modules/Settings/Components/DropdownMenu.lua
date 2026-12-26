local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local Roact = require(CorePackages.Packages.Roact)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local t = require(CorePackages.Packages.t)
local ArgCheck = require(CorePackages.Workspace.Packages.ArgCheck)

local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local useStyle = UIBlox.Core.Style.useStyle
local BaseMenu = UIBlox.App.Menu.BaseMenu

local iconsactionstruncationExpand_small = Images["icons/actions/truncationExpand_small"]

local wrapped = ArgCheck.wrap(t.strictInterface({
	buttonSize = t.UDim2,
	dropdownList = t.table,
	selectedIndex = t.number,
	onSelection = t.callback,
	layoutOrder = t.number,
}))

local function DropdownMenu(props)
	assert(wrapped(props))

	local style = useStyle()
	local captionHeader = style.Font.CaptionHeader
	local textSize = captionHeader.RelativeSize * style.Font.BaseSize
	local color
	if style.UIBloxThemeEnabled then
		color = style.color("ControlInputBackground")
	else
		color = Color3.fromRGB(79, 84, 95)
	end

	local state, setState = React.useState(false)
	local buttonProps, setButtonProps = React.useState({})

	local callback = React.useCallback(function()
		setState(not state)
	end)

	React.useEffect(function()
		local dict = {}
		for selectedIndex, text in pairs(props.dropdownList) do
			dict[selectedIndex] = {
				text = text,
				fontStyle = {
					Font = captionHeader.Font,
					RelativeSize = captionHeader.RelativeSize,
				},
				onActivated = function()
					props.onSelection(selectedIndex)
					setState(false)
				end,
				leftPaddingOffset = -12,
				selected = selectedIndex == props.selectedIndex,
				selectedIconPaddingRight = 12,
			}
		end
		setButtonProps(dict)
	end, { props.dropdownList, props.selectedIndex })

	return Roact.createElement("Frame", {
		Size = props.buttonSize,
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ZIndex = 3,
	}, {
		SpawnButton = Roact.createElement("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			Text = props.dropdownList[props.selectedIndex],
			TextColor3 = Color3.new(1, 1, 1),
			TextSize = textSize,
			FontFace = normalizeFontFace(style.Tokens.Typography.CaptionLarge.Font),
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundColor3 = color,
			BackgroundTransparency = 0,
			LayoutOrder = props.layoutOrder,
			[Roact.Event.Activated] = callback,
		}, {
			UICorner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
			UIPadding = Roact.createElement("UIPadding", { PaddingLeft = UDim.new(0, 12) }),
			UIStroke = Roact.createElement("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.new(1, 1, 1),
				Thickness = 1,
				Transparency = 0.8,
			}),
			Arrow = Roact.createElement(ImageSetLabel, {
				Image = iconsactionstruncationExpand_small,
				BackgroundTransparency = 1,
				Size = UDim2.new(0, 16, 0, 16),
				Position = UDim2.new(1, -28, 0.5, -8),
			}),
		}),
		Dropdown = state and Roact.createElement(BaseMenu, {
			buttonProps = buttonProps,
			position = UDim2.new(0, 0, 1, 6),
			layoutOrder = 2,
			elementHeight = 40,
			background = { Color = color },
			showDropShadow = true,
		}),
	})
end

return DropdownMenu