local AdPlayer = script:FindFirstAncestor("AdPlayer")
local parent = AdPlayer.Parent
local React = require(parent.React)
local AdGuiInteractivity = require(parent.AdGuiInteractivity)
local ReactOtter = require(parent.ReactOtter)
local Foundation = require(parent.Foundation)
local Text = Foundation.Text
local View = Foundation.View
local Image = Foundation.Image
local useTokens = Foundation.Hooks.useTokens
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local Flags = require(AdPlayer.Flags)
local components = script:FindFirstAncestor("components")
local AdLabelComponent = require(components.AdLabelComponent)
local LinearProgressComponent = require(components.LinearProgressComponent)
local AdDropdownMenu = AdGuiInteractivity.AdDropdownMenu

local adDropdownButtonDefault = Flags.GetAdDropdownButtonDefault()
local adDropdownButtonOpen = Flags.GetAdDropdownButtonOpen()
local adPlayerExitButton = Flags.GetAdPlayerExitButton()

local font = Font.new("rbxasset://fonts/families/Inconsolata.json", Enum.FontWeight.Regular, Enum.FontStyle.Normal)

local function ExitButtonComponent(props)
	local tokens = useTokens()

	return React.createElement(View, {
		tag = "size-900 radius-circle",
		backgroundStyle = tokens.Color.Common.Scrim,
		onActivated = props.showExitConfirmationModal,
	}, {
		icon = React.createElement(Image, {
			tag = "size-600 radius-circle position-center-center anchor-center-center",
			Image = adPlayerExitButton,
		}),
	})
end

local function TimerComponent(props)
	return React.createElement(Text, {
		tag = "size-0-500 auto-x content-emphasis",
		LayoutOrder = 2,
		Text = props.alpha:map(function(value): string
			local rounded = math.ceil((1 - value) * props.totalDuration)
			return string.format("%02i:%02i", rounded // 60, rounded % 60)
		end),
		fontStyle = {
			Font = font,
			FontSize = 14,
		},
	})
end

local function ScrimComponent(props)
	local tokens = useTokens()

	local groupTransparency, fn = ReactOtter.useAnimatedBinding(0)
	React.useEffect(function()
		if props.showScrim then
			fn(ReactOtter.instant(0))
		else
			local flag = false
			task.delay(2, function()
				if not flag then
					fn(ReactOtter.spring(1))
				end
			end)

			return function()
				flag = true
			end
		end

		return nil
	end, { props.showScrim })

	local clone = table.clone(props.children or {})
	clone.scrim = React.createElement(View, {
		tag = "size-full",
		backgroundStyle = tokens.Color.Common.Scrim,
		ZIndex = -1,
	})

	return React.createElement(View, {
		tag = "size-full",
		GroupTransparency = groupTransparency,
		ZIndex = 0,
	}, clone)
end

local function TopContainer(props)
	return React.createElement(
		View,
		{ tag = "size-full-1500 anchor-top-center position-top-center padding-x-medium padding-y-medium" },
		props.children
	)
end

local function BottomContainer(props)
	return React.createElement(View, {
		tag = "size-full-700 anchor-bottom-center padding-x-medium",
		Position = UDim2.new(0.5, 0, 1, -24),
	}, props.children)
end

local function BottomContainerListContainer(props)
	return React.createElement(
		View,
		{ tag = "size-full-500 row align-x-left align-y-center gap-medium" },
		props.children
	)
end

local forwardRef = React.forwardRef(function(props, p)
	local state, setState = React.useState(false)
	local state2, setState2 = React.useState(false)
	local tokens = useTokens()

	local function dismissModals() -- 2 equivalent calls inferred from this helper
		props.setPaused(false)
		props.dismissModals()
		setState(false)
	end

	local function handleToggleAdsModal()
		dismissModals() -- inferred equivalent call

		if not state then
			props.setPaused(true)
			setState(true)
		end
	end

	React.useImperativeHandle(p, function()
		return { dismissModals = dismissModals }
	end)

	React.useEffect(function()
		if state2 then
			setState2(false)
		end
	end, { state2 })

	return React.createElement(View, {
		tag = "size-full",
		onActivated = function()
			dismissModals() -- inferred equivalent call
			setState2(true)
		end,
		stateLayer = { affordance = StateLayerAffordance.None },
	}, {
		persistentBottom = React.createElement(BottomContainer, {}, {
			adDropdownMenu = React.createElement(AdDropdownMenu, {
				showDropDownMenu = state,
				onWhyThisAdActivated = props.showWhyThisAd,
				onReportAdActivated = props.showReportAdModal,
				transparency = 0.2,
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.fromOffset(0, -tokens.Padding.Small),
			}),
			leftBottomListContainer = React.createElement(BottomContainerListContainer, {}, {
				adLabel = React.createElement(AdLabelComponent, {
					Image = if state then adDropdownButtonOpen else adDropdownButtonDefault,
					handleToggleAdsModal = handleToggleAdsModal,
				}),
			}),
		}),
		scrim = React.createElement(ScrimComponent, {
			showScrim = state or props.parentModalOpen or state2,
		}, {
			fadingBottom = React.createElement(BottomContainer, {}, {
				progressBar = React.createElement(LinearProgressComponent, {
					alpha = props.alpha,
					Size = UDim2.new(1, 0, 0, 2),
					Position = UDim2.fromScale(0.5, 1),
					AnchorPoint = Vector2.new(0.5, 1),
				}),
				bottomListContainer = React.createElement(BottomContainerListContainer, {}, {
					dummyAdLabel = React.createElement(AdLabelComponent, { Visible = false }),
					timer = React.createElement(TimerComponent, {
						alpha = props.alpha,
						totalDuration = props.totalDuration,
					}),
				}),
			}),
			top = React.createElement(TopContainer, {}, {
				closeButton = React.createElement(ExitButtonComponent, {
					showExitConfirmationModal = props.showExitConfirmationModal,
				}),
			}),
		}),
	})
end)

return forwardRef