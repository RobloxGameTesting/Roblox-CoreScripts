local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local Text = Foundation.Text
local View = Foundation.View

local function AdCampaignCreatedToast(props)
	local overlay = Foundation.Hooks.useOverlay()
	local tokens = Foundation.Hooks.useTokens()

	React.useEffect(function()
		local thread = task.delay(5, props.onClose)
		return function()
			task.cancel(thread)
		end
	end, { props.onClose })

	if overlay == nil then
		return nil
	end

	local testId = props.testId or "AdCampaignCreatedToast"
	local hasOnActionActivated = props.actionText ~= nil and props.onActionActivated ~= nil

	return ReactRoblox.createPortal(
		React.createElement(View, {
			Position = UDim2.new(0.5, 0, 1, -tokens.Padding.XLarge),
			ZIndex = 999,
			tag = "row align-y-center gap-medium anchor-bottom-center auto-xy padding-x-large padding-y-xsmall radius-medium bg-system-contrast",
			testId = testId,
		}, {
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				Text = props.title,
				tag = "auto-xy padding-y-small text-body-medium content-inverse-emphasis",
			}),

			Action = if hasOnActionActivated
				then React.createElement(View, {
					LayoutOrder = 2,
					onActivated = props.onActionActivated,
					tag = "auto-xy",
					testId = `{testId}.Action`,
				}, {
					Label = React.createElement(Text, {
						RichText = true,
						Text = `<u>{props.actionText}</u>`,
						tag = "auto-xy text-body-medium content-inverse-emphasis",
					}),
				})
				else nil,
		}),
		overlay
	)
end

return AdCampaignCreatedToast