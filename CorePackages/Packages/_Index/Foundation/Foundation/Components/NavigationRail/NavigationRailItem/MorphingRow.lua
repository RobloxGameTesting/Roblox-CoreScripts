local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local Flags = require(Foundation.Utility.Flags)
local MorphingRowIndicator = require(script.Parent.MorphingRowIndicator)
local StateLayerAffordance = require(Foundation.Enums.StateLayerAffordance)
local StatusIndicatorSize = require(Foundation.Enums.StatusIndicatorSize)
local Text = require(Foundation.Components.Text)
local Types = require(Foundation.Components.Types)
local View = require(Foundation.Components.View)
local blendTransparencies = require(Foundation.Utility.blendTransparencies)
local getLabelTransparency = require(script.Parent.Parent.getLabelTransparency)
local joinBindables = require(Foundation.Utility.joinBindables)
local useTokens = require(Foundation.Providers.Style.useTokens)

local function mapOffset(metrics, callback, callback2) -- 6 equivalent calls inferred from this helper
	return metrics:map(function(value): UDim2
		local yOffset = if callback2 ~= nil then callback2(value) else 0
		return UDim2.fromOffset(callback(value), yOffset)
	end)
end

local function MorphingRow(props)
	local tokens = useTokens()
	local size_1000 = tokens.Size.Size_1000
	local size_600 = tokens.Size.Size_600
	local size_200 = tokens.Size.Size_200
	local size_1400 = tokens.Size.Size_1400
	local size_ = if props.showCaption then size_1400 else size_1000
	local yOffset = tokens.Typography.CaptionSmall.FontSize * tokens.Typography.CaptionSmall.LineHeight
	local v = (size_1000 - size_600) / 2
	local sum = v + size_600 + tokens.Size.Size_100

	local value = props.indicator and props.indicator.value
	local flag = value ~= nil
	local flag2 = value ~= nil and value >= 10
	local thicker = tokens.Stroke.Thicker
	local size_50 = tokens.Size.Size_50

	local size_2 = if flag then tokens.Size.Size_400 else tokens.Size.Size_200
	local size_3 = if flag then tokens.Size.Size_500 else size_2

	local large = if flag then StatusIndicatorSize.Large else nil

	local badgeWidth, setBadgeWidth = React.useBinding(0)
	local yOffset2 = size_3 + thicker * 2
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		local v = guiObject.AbsoluteSize.X
		local y = guiObject.AbsoluteSize.Y

		if yOffset2 > 0 and y > 0 then
			v = v * yOffset2 / y
		end
		setBadgeWidth(v)
	end, { setBadgeWidth, yOffset2 })
	React.useEffect(function()
		if props.indicator == nil then
			setBadgeWidth(0)
		end
	end, { props.indicator, setBadgeWidth })

	local metrics = React.useMemo(
		function()
			local size_300 = tokens.Size.Size_300
			local size_100 = tokens.Size.Size_100
			local sum2 = size_300 + size_100 + size_1000 / 2
			local size_1000_2 = size_1000
			local v2 = if props.showCaption then sum + yOffset + size_200 else size_1000

			local difference = sum2 - size_1000 / 2

			return React.joinBindings({
				railWidth = props.railWidth,
				progress = props.collapseProgress,
			}):map(function(value)
				local railWidth = value.railWidth
				local progress = value.progress
				local difference2 = railWidth - 2 * size_300
				local boxWidth = size_ + (1 - progress) * (difference2 - size_)

				local boxLeft
				if Flags.FoundationNavigationRailPixelSnap then
					boxLeft = math.floor(if props.showCaption then (sum2 - size_ / 2) * progress + size_300 * (1 - progress) else size_100 * progress)
				elseif props.showCaption then
					boxLeft = (sum2 - size_ / 2) * progress + size_300 * (1 - progress)
				else
					boxLeft = size_100 * progress
				end
				local slotLeft
				if Flags.FoundationNavigationRailPixelSnap then
					slotLeft = (if props.showCaption then difference else size_100) - boxLeft
				elseif props.showCaption then
					slotLeft = difference - boxLeft
				else
					slotLeft = size_100 * (1 - progress)
				end
				local glyphRight = slotLeft + v + size_600
				local trailingRight = boxWidth - size_200
				return {
					progress = progress,
					flowWidth = if props.showCaption then railWidth else difference2,
					boxWidth = boxWidth,
					boxLeft = boxLeft,
					height = size_1000_2 + progress * (v2 - size_1000_2),
					slotLeft = slotLeft,
					glyphRight = glyphRight,
					trailingRight = trailingRight,
				}
			end)
		end,
		{
			props.railWidth,
			props.collapseProgress,
			props.showCaption,
			tokens,
			size_1000,
			size_600,
			size_200,
			size_,
			yOffset,
			sum,
			v,
		}
	)

	local result = React.useMemo(
		function()
			return {
				containerSize = mapOffset(metrics, function(p) -- inferred equivalent call
					return p.flowWidth
				end, function(p)
					return p.height
				end),
				boxSize = mapOffset(metrics, function(p) -- inferred equivalent call
					return p.boxWidth
				end, function(p)
					return p.height
				end),
				boxPosition = mapOffset(metrics, function(p) -- inferred equivalent call
					return p.boxLeft
				end),
				iconPosition = mapOffset(metrics, function(p) -- inferred equivalent call
					return p.slotLeft
				end),
				sidePosition = mapOffset(metrics, function(p) -- inferred equivalent call
					return p.slotLeft + size_1000
				end),
				sideSize = joinBindables(
					{ metrics = metrics, badgeWidth = badgeWidth },
					function(p): UDim2
						local metrics = p.metrics

						local v = if p.badgeWidth > 0 then p.badgeWidth + size_200 - thicker else 0

						return UDim2.fromOffset(
							math.max(0, metrics.boxWidth - (metrics.slotLeft + size_1000) - v),
							size_1000
						)
					end
				),
				sideTransparency = metrics:map(function(value)
					return getLabelTransparency(value.progress)
				end),
				captionTransparency = metrics:map(function(value)
					return getLabelTransparency(1 - value.progress)
				end),
				captionPosition = mapOffset(metrics, function(p) -- inferred equivalent call
					return p.slotLeft + size_1000 / 2
				end, function(_)
					return sum
				end),
				expandedIndicatorPosition = metrics:map(function(value)
					return UDim2.fromOffset(value.boxLeft + value.trailingRight + thicker, size_1000 / 2)
				end),
				collapsedIndicatorPosition = metrics:map(function(value): UDim2
					local sum = value.boxLeft + value.glyphRight
					if flag then
						local v2
						if props.showCaption then
							v2 = v - (tokens.Size.Size_200 - thicker)
						else
							v2 = 0
						end

						local yOffset = v2 - thicker
						if flag2 then
							return UDim2.fromOffset(
								sum + tokens.Size.Size_250 + thicker * 2,
								yOffset
							)
						end
						return UDim2.fromOffset(sum + tokens.Size.Size_50, yOffset)
					end
					return UDim2.fromOffset(sum - size_50, v + size_50)
				end),
			}
		end,
		{
			metrics,
			size_1000,
			sum,
			thicker,
			size_200,
			badgeWidth,
			flag,
			flag2,
			props.showCaption,
			tokens,
			v,
			size_50,
		}
	)

	local isResizing = props.isResizing == true
	local hasIndicator = props.indicator ~= nil
	local v2 = hasIndicator and (isResizing or result.sideTransparency:getValue() < 1)
	local v3 = hasIndicator and (isResizing or result.captionTransparency:getValue() < 1)

	return React.createElement(View, {
		Size = result.containerSize,
		LayoutOrder = props.LayoutOrder,
	}, {
		Box = React.createElement(View, {
			Position = result.boxPosition,
			Size = result.boxSize,
			tag = {
				["radius-medium clip"] = true,
				["bg-shift-200"] = props.isActive,
			},
			ZIndex = 2,
			onActivated = props.onActivated,
			onStateChanged = props.onStateChanged,
			selection = {
				Selectable = props.onActivated ~= nil,
			},
			stateLayer = if props.onActivated == nil then { affordance = StateLayerAffordance.None } else nil,
			ref = props.rowRef,
			testId = `{props.testId}--row`,
		}, {
			Caption = if props.showCaption
				then React.createElement(View, {
					AnchorPoint = Vector2.new(0.5, 0),
					Position = result.captionPosition,
					Size = UDim2.fromOffset(size_1400, yOffset),
				}, {
					Text = React.createElement(Text, {
						Text = props.text,
						textStyle = result.captionTransparency:map(
							function(transparency: number)
								return { Transparency = transparency }
							end
						),
						tag = {
							["size-full-0 auto-y text-caption-small text-align-x-center text-truncate-end"] = true,
							["content-emphasis"] = props.isActive,
							["content-default"] = not props.isActive,
						},
						testId = `{props.testId}--caption`,
					}),
				})
				else nil,

			Icon = React.createElement(View, {
				Position = result.iconPosition,
				tag = "row align-x-center align-y-center size-1000-1000",
			}, props.icon),
			Label = if props.showSideLabel
				then React.createElement(View, {
					Position = result.sidePosition,
					Size = result.sideSize,
					tag = "row align-y-center padding-x-small",
				}, {
					Text = React.createElement(Text, {
						Text = props.text,
						textStyle = result.sideTransparency:map(
							function(transparency: number)
								return { Transparency = transparency }
							end
						),
						tag = {
							["size-full-0 auto-y text-label-medium text-align-x-left text-truncate-end"] = true,
							["content-emphasis"] = props.isActive,
							["content-default"] = not props.isActive,
						},
						testId = `{props.testId}--text`,
					}),
				})
				else nil,
		}),

		ExpandedIndicator = if v2
			then React.createElement(View, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = result.expandedIndicatorPosition,
				onAbsoluteSizeChanged = onAbsoluteSizeChanged,
				ZIndex = 3,
				Size = UDim2.fromOffset(0, yOffset2),
				padding = thicker,
				tag = "auto-x",
				testId = `{props.testId}--indicator-expanded`,
			}, {
				Badge = React.createElement(MorphingRowIndicator, {
					indicator = props.indicator,
					size = large,
					transparency = result.sideTransparency,
					testId = `{props.testId}--expanded-badge`,
				}),
			})
			else nil,

		CollapsedIndicator = if v3
			then React.createElement(View, {
				AnchorPoint = if not flag then Vector2.new(0.5, 0.5)
					elseif flag2 then Vector2.new(1, 0)
					else Vector2.new(0.5, 0),
				Position = result.collapsedIndicatorPosition,
				ZIndex = 3,
				Size = UDim2.fromOffset(0, size_2 + thicker * 2),
				backgroundStyle = if props.indicatorPlate ~= nil
					then joinBindables(
						{ style = props.indicatorPlate, fade = result.captionTransparency },
						function(p)
							return {
								Color3 = p.style.Color3,
								Transparency = blendTransparencies(p.style.Transparency, p.fade),
							}
						end
					)
					else nil,
				tag = "auto-x radius-circle",

				testId = `{props.testId}--indicator-collapsed`,
			}, {
				Badge = React.createElement(MorphingRowIndicator, {
					indicator = props.indicator,
					mask = props.indicatorMask,
					transparency = result.captionTransparency,
					testId = `{props.testId}--collapsed-badge`,
				}),
			})
			else nil,
	})
end

return MorphingRow