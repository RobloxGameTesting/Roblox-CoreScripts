local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local FFlagBuildExperienceUnreadService = require(BuildExperience.Flags.FFlagBuildExperienceUnreadService)

local StatusIndicator = Foundation.StatusIndicator
local Text = Foundation.Text
local View = Foundation.View

local StatusIndicatorVariant = Foundation.Enums.StatusIndicatorVariant

local useTokens = Foundation.Hooks.useTokens

local function BuildTabStrip(props)
	local tokens = useTokens()
	local testId = props.testId or "BuildTabStrip"
	local onActivated = props.onActivated

	local len = #props.tabs
	local v
	local children = {}
	for layoutOrder, tab in props.tabs do
		if tab.id == props.activeTabId then
			v = layoutOrder - 1
		end
		local id = tab.id
		local label = React.createElement(Text, {
			Text = tab.text,
			tag = "position-center-center anchor-center-center auto-xy text-label-medium content-emphasis",
		})
		if FFlagBuildExperienceUnreadService and tab.indicator ~= nil then
			label = React.createElement(
				View,
				{ tag = "row align-y-center gap-small position-center-center anchor-center-center auto-xy" },
				{
					Text = React.createElement(Text, {
						LayoutOrder = 1,
						Text = tab.text,
						tag = "auto-xy text-label-medium content-emphasis",
					}),
					AttentionDot = React.createElement(StatusIndicator, {
						LayoutOrder = 2,
						variant = StatusIndicatorVariant.Emphasis,
						testId = `{testId}.Tab.{id}.AttentionDot`,
					}),
				}
			)
		end
		children[tostring(id)] = React.createElement(View, {
			LayoutOrder = layoutOrder,
			tag = "fill size-0-1000 auto-y",
			selection = {
				Selectable = tab.isDisabled ~= true,
			},
			isDisabled = tab.isDisabled,
			onActivated = function()
				if onActivated ~= nil then
					onActivated(id)
				end
			end,
			testId = `{testId}.Tab.{id}`,
		}, {
			Text = React.createElement(
				View,
				{ tag = "size-full-full padding-x-medium padding-y-small" },
				{ Label = label }
			),
		})
	end

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "size-full-0 auto-y",
		testId = testId,
	}, {
		Divider = React.createElement(View, {
			Size = UDim2.new(1, 0, 0, tokens.Stroke.Thick),
			tag = "position-bottom-left anchor-bottom-left",
			backgroundStyle = tokens.Color.Stroke.Default,
			testId = `{testId}.Divider`,
		}),

		Tabs = React.createElement(
			View,
			{ ZIndex = 2, tag = "row size-full-0 auto-y" },
			children
		),

		Underline = React.createElement(View, {
			Visible = v ~= nil and len > 0,
			Size = UDim2.new(1 / math.max(len, 1), 0, 0, tokens.Stroke.Thick),
			Position = if props.activeOffset
				then props.activeOffset:map(function(value: number)
					return UDim2.fromScale(value / math.max(len, 1), 1)
				end)
				else UDim2.fromScale((v or 0) / math.max(len, 1), 1),
			ZIndex = 3,
			tag = "anchor-bottom-left bg-system-contrast",
			testId = `{testId}.Underline`,
		}),
	})
end

return BuildTabStrip