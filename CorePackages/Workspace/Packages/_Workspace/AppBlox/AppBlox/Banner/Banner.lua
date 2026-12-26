local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local Cryo = require(parent.Cryo)
local React = require(parent.React)
local Foundation = require(parent.Foundation)

local Button = Foundation.Button
local BannerBadge = require(script.Parent.BannerBadge)
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image

local v = {
	isContained = true,
	width = UDim.new(1, 0),
	tags = { container = "col auto-y" },
}

local function Banner(p)
	local joined = Cryo.Dictionary.join(v, p)
	local tag = "col auto-y"
	if joined.isContained then
		tag ..= " " .. "radius-medium padding-large stroke-standard stroke-default bg-shift-100"
	end

	local hasBadges = joined.badges and #joined.badges > 0
	local v2 = joined.buttons
		and #joined.buttons < 2
		and not joined.image
		and not joined.body
		and not hasBadges
		and not joined.onDismiss

	local children = React.useMemo(function()
		local children = {}
		if joined.buttons and #joined.buttons > 0 then
			for i, button in joined.buttons do
				children["banner-button-" .. i] = React.createElement(
					Button,
					Cryo.Dictionary.join({
						LayoutOrder = i + 1,
						size = Foundation.Enums.InputSize.Small,
						testId = "--banner-button-" .. i,
					}, button)
				)
			end
		end
		return children
	end, { joined.buttons })

	local children2 = React.useMemo(function()
		local children = {}
		if joined.badges then
			for i, badge in ipairs(joined.badges) do
				children["banner-badge-" .. i] = React.createElement(
					BannerBadge,
					Cryo.Dictionary.join({
						testId = "--banner-badge-" .. i,
						LayoutOrder = i + 1,
					}, badge)
				)
			end
		end
		return children
	end, { joined.badges })

	local dismiss = React.useMemo(function()
		if not joined.onDismiss then
			return nil
		end
		return (React.createElement(IconButton, {
			testId = hasBadges and "--banner-badges-dismiss" or "--banner-dismiss",
			LayoutOrder = if hasBadges then 1 else 3,
			icon = Foundation.Enums.IconName.XSmall,
			isCircular = true,
			variant = Foundation.Enums.ButtonVariant.Utility,
			onActivated = joined.onDismiss,
		}))
	end, { joined.onDismiss, hasBadges })

	return React.createElement(View, {
		LayoutOrder = joined.LayoutOrder,
		Size = UDim2.new(joined.width.Scale, joined.width.Offset, 0, 0),
		testId = "--banner",
		tag = tag,
	}, {
		BadgesRow = if hasBadges
			then React.createElement(
				View,
				{
					tag = "row auto-y size-full-0 flex-between gap-large align-y-center padding-bottom-large",
					LayoutOrder = 2,
				},
				{
					Badges = React.createElement(
						View,
						{ LayoutOrder = 1, testId = "--banner-badges", tag = "row auto-xy gap-small fill" },
						children2
					),
					Dismiss = if dismiss
						then React.createElement(
							View,
							{ tag = "auto-xy", LayoutOrder = 2 },
							{ Dismiss = dismiss }
						)
						else nil,
				}
			)
			else nil,

		ContentRow = React.createElement(View, {
			tag = {
				["row auto-y size-full-0 gap-large"] = true,
				["align-y-center"] = v2,
			},
			LayoutOrder = 3,
		}, {
			Icon = if joined.icon and not joined.image
				then React.createElement(Icon, {
					testId = "--banner-icon",
					LayoutOrder = 1,
					size = Foundation.Enums.IconSize.Large,
					name = joined.icon,
					variant = joined.iconVariant,
					style = joined.iconStyle,
				})
				else nil,

			Image = if joined.image
				then React.createElement(
					View,
					{ tag = "auto-xy flex-none bg-shift-100 radius-medium" },
					{
						Image = React.createElement(Image, {
							Image = joined.image,
							testId = "--banner-image",
							tag = "size-1800",
							ScaleType = Enum.ScaleType.Fit,
						}),
					}
				)
				else nil,

			Content = React.createElement(View, {
				LayoutOrder = 2,
				tag = {
					["auto-xy gap-small align-x-left fill"] = true,
					["col flex-fill"] = not v2,
					["row align-y-center flex-between"] = v2,
				},
			}, {
				Title = React.createElement(Text, {
					Text = joined.title,
					testId = "--banner-title",
					tag = "auto-xy text-title-medium content-emphasis fill text-wrap text-align-x-left",
					LayoutOrder = 1,
				}),
				InlineButton = if v2 and joined.buttons and joined.buttons[1]
					then React.createElement(
						Button,
						Cryo.Dictionary.join({
							tag = "auto-xy shrink",
							LayoutOrder = 2,
							testId = "--banner-button-inline",
						}, joined.buttons[1])
					)
					else nil,

				Subcontent = if not v2
					then React.createElement(
						View,
						{ tag = "auto-xy col gap-large shrink", LayoutOrder = 2 },
						{
							Body = if joined.body
								then React.createElement(Text, {
									testId = "--banner-body",
									Text = joined.body,
									tag = "auto-xy text-body-medium content-default text-wrap text-align-x-left",
									LayoutOrder = 1,
									RichText = true,
								})
								else nil,

							Buttons = React.createElement(
								View,
								{
									tag = "row auto-xy grow gap-small wrap",
									LayoutOrder = 2,
									testId = "--banner-buttons",
								},
								children
							),
						}
					)
					else nil,
			}),

			Dismiss = if not hasBadges then dismiss else nil,
		}),
	})
end

return React.memo(Banner)