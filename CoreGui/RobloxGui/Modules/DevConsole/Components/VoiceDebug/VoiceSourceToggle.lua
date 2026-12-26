local CorePackages = game:GetService("CorePackages")
local Roact = require(CorePackages.Packages.Roact)

local Constants = require(script.Parent.Parent.Parent.Constants)
local VoiceDebugSource = require(script.Parent.VoiceDebugSource)

local InExperience = VoiceDebugSource.InExperience
local Party = VoiceDebugSource.Party

local list = {
	{ source = InExperience, label = "In-experience" },
	{ source = Party, label = "Party voice" },
}

local udim = UDim.new(0, 8)

local function resolveActivatedSource(source: string, source2: string): string? -- 1 equivalent call inferred from this helper
	if source == source2 then
		return nil
	end
	return source2
end

local function Segment(props, flag: boolean, layoutOrder: number, fn)
	local textColor = flag and Constants.Color.Text or Constants.Color.BorderGray

	return Roact.createElement("TextButton", {
		Text = props.label,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 20),
		LayoutOrder = layoutOrder,
		Font = Constants.Font.MainWindow,
		TextSize = Constants.DefaultFontSize.MainWindow + -2,
		TextColor3 = textColor,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		[Roact.Event.Activated] = fn,
	}, {
		Padding = Roact.createElement("UIPadding", {
			PaddingLeft = udim,
			PaddingRight = udim,
		}),
		Underline = flag and Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, 0),
			Size = UDim2.new(1, -8, 0, 2),
			BackgroundColor3 = Constants.Color.SelectedBlue,
			BorderSizePixel = 0,
		}) or nil,
	})
end

local function VoiceSourceToggle(props)
	local segmentsBySource = {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}

	for k, props2 in list do
		segmentsBySource[props2.source] = Segment(props2, props.source == props2.source, k, function()
			local activatedSource = resolveActivatedSource(props.source, props2.source) -- inferred equivalent call
			if activatedSource then
				props.onSourceChanged(activatedSource)
			end
		end)
	end

	return Roact.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.new(0, 0, 0, 20),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	}, segmentsBySource)
end

return VoiceSourceToggle