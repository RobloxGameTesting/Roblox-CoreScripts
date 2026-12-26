local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Button = Foundation.Button
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local Enums = Foundation.Enums

local GetFFlagCurrencyTransferFlowUIImprovementFix = require(CurrencyTransfers.Flags.GetFFlagCurrencyTransferFlowUIImprovementFix)

local function TransferAmountOptionChips(props)
	local children = React.useMemo(function()
		local children = {}
		local fFlagCurrencyTransferFlowUIImprovementFix = GetFFlagCurrencyTransferFlowUIImprovementFix()

		for layoutOrder, chip in ipairs(props.chips) do
			local flag = props.selectedAmount == chip.amount

			if fFlagCurrencyTransferFlowUIImprovementFix then
				children[layoutOrder] = React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.new(0, 0, 0, 52),
					BackgroundTransparency = 1,
					LayoutOrder = layoutOrder,
				}, {
					ChipFrame = React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 0, 52),
						BackgroundTransparency = 1,
					}, {
						Layout = React.createElement("UIListLayout", {
							FillDirection = Enum.FillDirection.Vertical,
							HorizontalAlignment = Enum.HorizontalAlignment.Center,
							VerticalAlignment = Enum.VerticalAlignment.Center,
						}),
						ChipButton = React.createElement(Button, {
							text = chip.text,
							icon = Enums.IconName.Robux,
							variant = if flag then ButtonVariant.Subtle else ButtonVariant.Standard,
							size = Enums.ChipSize.Medium,
							onActivated = function() end,
						}),
					}),
					TouchTarget = React.createElement("TextButton", {
						Size = UDim2.new(1, 0, 0, 52),
						BackgroundTransparency = 1,
						Text = "",
						ZIndex = 5,

						[React.Event.Activated] = function()
							props.onChipSelected(chip.amount)
						end,

						[React.Event.InputBegan] = function(_, input)
							if input.UserInputType == Enum.UserInputType.Touch then
								props.onChipSelected(chip.amount)
							end
						end,
					}),
				})
			else
				children[layoutOrder] = React.createElement(Button, {
					text = chip.text,
					icon = Enums.IconName.Robux,
					onActivated = function()
						props.onChipSelected(chip.amount)
					end,
					LayoutOrder = layoutOrder,
					variant = if flag then ButtonVariant.Subtle else ButtonVariant.Standard,
					size = Enums.ChipSize.Medium,
				})
			end
		end

		return children
	end, { props.chips, props.selectedAmount, props.onChipSelected })

	return React.createElement(View, {
		tag = "row align-x-center align-y-center gap-small auto-xy padding-y-medium",
		LayoutOrder = props.layoutOrder or 1,
	}, {
		ChipsContainer = React.createElement(
			View,
			{ tag = "row align-x-center align-y-center gap-small auto-xy" },
			table.unpack(children)
		),
	})
end

return TransferAmountOptionChips