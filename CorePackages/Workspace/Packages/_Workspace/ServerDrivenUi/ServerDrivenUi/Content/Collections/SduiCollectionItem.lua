local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local React = require(parent.React)
local Cryo = require(parent.Cryo)

local ImpressionsTagUtility = require(parent.Impressions).ImpressionsTagUtility
local combineReactTags = require(parent.RoactUtils).combineReactTags
local VideoUtils = require(parent.VideoUtils)
local ViewportAutoplayColSpanAttribute = VideoUtils.ViewportAutoplayColSpanAttribute
local ViewportAutoplayCellHorizontalPaddingAttribute = VideoUtils.ViewportAutoplayCellHorizontalPaddingAttribute

local FFlagSduiOptionSelectorAnchorTag = require(parent.SharedFlags).FFlagSduiOptionSelectorAnchorTag
local FFlagLuaAppSduiSearchResultsVideoPreview = require(parent.SharedFlags).FFlagLuaAppSduiSearchResultsVideoPreview

local function SduiCollectionItem(props)
	local layoutOrder = props.layoutOrder
	local size = props.size
	local position = props.position
	local anchorPoint = props.anchorPoint
	local zIndex = props.zIndex
	local automaticSize = props.automaticSize
	local innerWrapperSize = props.innerWrapperSize
	local ref = React.useRef(nil)
	React.useEffect(function()
		ImpressionsTagUtility.AddTag(ref, props.impressionsTag, props.index)
		return function()
			ImpressionsTagUtility.RemoveTag(ref, props.impressionsTag, props.index)
		end
	end, { ref, props.impressionsTag, props.index })

	local ref2 = React.useCallback(function(current)
		ref.current = current
		if current then
			ImpressionsTagUtility.AddTag(ref, props.impressionsTag, props.index)
		end
	end, { props.impressionsTag, props.index })

	local ref3 = if FFlagLuaAppSduiSearchResultsVideoPreview then React.useRef(nil) else nil
	if FFlagLuaAppSduiSearchResultsVideoPreview then
		local autoplayColSpan = props.autoplayColSpan
		local autoplayCellHorizontalPadding = props.autoplayCellHorizontalPadding
		React.useEffect(function()
			local current = ref3.current
			if not current or autoplayColSpan == nil then
				return nil
			end
			current:SetAttribute(ViewportAutoplayColSpanAttribute, autoplayColSpan)
			current:SetAttribute(ViewportAutoplayCellHorizontalPaddingAttribute, autoplayCellHorizontalPadding)
			return function()
				current:SetAttribute(ViewportAutoplayColSpanAttribute, nil)
				current:SetAttribute(ViewportAutoplayCellHorizontalPaddingAttribute, nil)
			end
		end, { autoplayColSpan, autoplayCellHorizontalPadding })
	end

	local callback = React.useCallback(function(p)
		if props.onItemSizeChanged then
			props.onItemSizeChanged(props.index, p)
		end
	end, { props.onItemSizeChanged, props.index })

	local children
	if innerWrapperSize ~= nil then
		children = {
			InnerWrapper = React.createElement("Frame", {
				ref = ref2,
				Size = innerWrapperSize,
				Position = UDim2.fromScale(0, 0),
				BackgroundTransparency = 1,
			}, props.children),
		}
	else
		children = props.children
	end

	if props.minHeightBinding then
		children = Cryo.Dictionary.join(children or {}, {
			SizeConstraint = React.createElement("UISizeConstraint", {
				MinSize = props.minHeightBinding:map(function(value: number?)
					return Vector2.new(0, if value and value > 0 then value else 0)
				end),
			}),
		})
	end

	return React.createElement("Frame", {
		ref = if innerWrapperSize ~= nil then (if FFlagLuaAppSduiSearchResultsVideoPreview then ref3 else nil) else ref2,

		AnchorPoint = anchorPoint,
		Position = position,
		Size = size,
		LayoutOrder = layoutOrder or props.index,
		ZIndex = zIndex,
		BackgroundTransparency = 1,
		AutomaticSize = automaticSize,
		[React.Change.AbsoluteSize] = if props.onItemSizeChanged then callback else nil,
		[React.Tag] = if FFlagSduiOptionSelectorAnchorTag or FFlagLuaAppSduiSearchResultsVideoPreview
			then combineReactTags(props.tag, if props.testId then `data-testid={props.testId}` else nil)
			elseif props.testId then `data-testid={props.testId}`
			else nil,
	}, children)
end

return React.memo(SduiCollectionItem)