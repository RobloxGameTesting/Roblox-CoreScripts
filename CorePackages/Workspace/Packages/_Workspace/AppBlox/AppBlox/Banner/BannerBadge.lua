local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)

local useTokens = Foundation.Hooks.useTokens
local Icon = Foundation.Icon
local View = Foundation.View
local Text = Foundation.Text
local withDefaults = Foundation.Utility.withDefaults
local withCommonProps = Foundation.Utility.withCommonProps

local IconSize = Foundation.Enums.IconSize

local IconPosition = Foundation.Enums.IconPosition

local v = { testId = "--badge" }

local function BannerBadge(p, ref)
	local result = withDefaults(p, v)

	local tokens = useTokens()

	local xSmall = IconSize.XSmall

	local result2 = React.useMemo(function()
		if typeof(result.icon) == "string" then
			return {
				name = result.icon,
				position = IconPosition.Left,
			}
		end
		return result.icon
	end, { result.icon })

	local hasText = result.text ~= nil and #result.text > 0

	local v2 = {
		container = {
			tag = "radius-circle row align-y-center align-x-center gap-xsmall",
			backgroundStyle = tokens.Color.Shift.Shift_300,
			stroke = nil,
		},
		text = { tag = "auto-xy text-label-small" },
		content = { style = tokens.Color.Content.Emphasis },
	}

	if hasText then
		v2.container.tag = v2.container.tag .. " size-0-600 auto-x padding-x-small"
	else
		v2.container.tag = v2.container.tag .. " size-600"
	end

	local icon
	if result2 ~= nil then
		icon = React.createElement(Icon, {
			name = result2.name,
			variant = result2.variant,
			size = xSmall,
			style = v2.content.style,
			LayoutOrder = if result2.position == IconPosition.Left then 1 else 3,
			testId = `{result.testId}--icon`,
		})
	end

	return React.createElement(
		View,
		withCommonProps(result, {
			backgroundStyle = v2.container.backgroundStyle,
			tag = v2.container.tag,
			ref = ref,
		}),
		{
			Icon = icon,
			Text = if hasText
				then React.createElement(Text, {
					Text = result.text,
					textStyle = v2.content.style,
					RichText = true,
					LayoutOrder = 2,
					tag = v2.text.tag,
					testId = `{result.testId}--text`,
				})
				else nil,
		}
	)
end

return React.memo(React.forwardRef(BannerBadge))