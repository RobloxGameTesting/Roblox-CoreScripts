local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local useLibraryAudioScrubInput = require(script.Parent.useLibraryAudioScrubInput)

local View = Foundation.View

local function LibraryAudioScrubInput(props)
	local ref, v = useLibraryAudioScrubInput({
		onScrubStarted = props.onScrubStarted,
		onScrub = props.onScrub,
		onScrubEnded = props.onScrubEnded,
	})
	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-full-0 auto-y",
	}, {
		Slider = props.children,
		ScrubInput = if props.isDisabled
			then nil
			else React.createElement("TextButton", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				AutoButtonColor = false,
				BackgroundTransparency = 1,
				Position = UDim2.fromScale(0.5, 0.5),
				Selectable = false,
				Size = UDim2.new(1, 0, 1, 24),
				Text = "",
				ZIndex = 2,
				ref = ref,
				[React.Event.InputBegan] = v,
			}),
	})
end

return LibraryAudioScrubInput