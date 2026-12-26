local parent = script.Parent
local parent2 = parent.Parent
local React = require(parent2.React)
local Foundation = require(parent2.Foundation)
local Localization = require(parent2.Localization)
local Icon = Foundation.Icon
local View = Foundation.View
local Text = Foundation.Text
local Menu = Foundation.Menu
local Enums = Foundation.Enums
local WhyThisAdModal = require(parent.WhyThisAdModal)
local AdDisclosureTelemetry = require(parent.AdDisclosureTelemetry)

local useLocalization = Localization.Hooks.useLocalization

local function AdLabel(props)
	local localization = useLocalization({
		adLabel = "Feature.EnhancedVideo.Label.Ad",
		whyThisAdLabel = "Feature.GameDetails.Action.WhyThisAd",
		errorAdDisclosureText = "Feature.GameDetails.Message.SponsoredDisclosure.Error",
	})

	local items = {
		{ id = "whyThisAd", icon = Enums.IconName.CircleI, text = localization.whyThisAdLabel },
	}

	local isOpen, setIsOpen = React.useState(false)
	local state, setState = React.useState(false)

	local function toggleMenu(enabled: boolean) -- 3 equivalent calls inferred from this helper
		AdDisclosureTelemetry.logAdDisclosureMenuToggled(enabled)
		setIsOpen(enabled)
	end

	local function toggleWhyThisAdModal(enabled: boolean) -- 2 equivalent calls inferred from this helper
		AdDisclosureTelemetry.logAdDisclosureWhyThisAdToggled(enabled)
		setState(enabled)
	end

	return React.createElement(
		View,
		{ tag = "size-full margin-bottom-medium" },
		{
			Menu = React.createElement(Menu, {
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(1, -10, 1, 0),
				isOpen = isOpen,
				items = items,
				size = Enums.InputSize.Medium,
				align = Enums.PopoverAlign.End,
				width = UDim.new(0, 180),
				onPressedOutside = function()
					toggleMenu(false) -- inferred equivalent call
				end,
				onActivated = function(kind: string)
					if kind == "whyThisAd" then
						toggleMenu(false) -- inferred equivalent call
						toggleWhyThisAdModal(true) -- inferred equivalent call
						props.sendPauseEvent()
					end
				end,
			}, {
				AdLabel = React.createElement(View, {
					tag = "row align-x-center align-y-center size-1300-600 stroke-standard stroke-default radius-small bg-over-media-100",
					onActivated = function()
						toggleMenu(not isOpen) -- inferred equivalent call
					end,
				}, {
					AdText = React.createElement(Text, {
						Text = localization.adLabel,
						tag = "size-0-full auto-x text-label-small",
						LayoutOrder = 1,
					}),
					TrailingIconWrapper = React.createElement(
						View,
						{ tag = "auto-xy padding-left-small", LayoutOrder = 2 },
						{
							MoreIcon = React.createElement(Icon, {
								name = Enums.IconName.CircleThreeDotsHorizontal,
								size = Enums.IconSize.XSmall,
							}),
						}
					),
				}),
			}),
			WhyThisAdModal = if state
				then React.createElement(WhyThisAdModal, {
					adDisclosureBody = if props.adDisclosureText ~= nil and props.adDisclosureText ~= ""
						then props.adDisclosureText
						else localization.errorAdDisclosureText,
					showAdPreferencesUrl = props.showAdPreferencesUrl,
					onClose = function()
						toggleWhyThisAdModal(false) -- inferred equivalent call
					end,
				})
				else nil,
		}
	)
end

return React.memo(AdLabel)