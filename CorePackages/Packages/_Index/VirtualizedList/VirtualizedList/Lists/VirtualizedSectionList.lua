-- 21 of 21 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Array = LuauPolyfill.Array
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local invariant = require(srcWorkspace.jsUtils.invariant)
local ViewabilityHelperModule = require(script.Parent.ViewabilityHelper)

local defaultKeyExtractor = require(script.Parent.VirtualizeUtils).keyExtractor

local View = require(srcWorkspace.Components.View.View)
local VirtualizedList = require(script.Parent.VirtualizedList)

local React = require(Packages.React)

local ItemWithSeparator

local VirtualizedSectionList = React.PureComponent:extend("VirtualizedSectionList")

function VirtualizedSectionList:init()
	self._updateHighlightMap = {}
	self._updatePropsMap = {}
	self._listRef = nil
	function self._captureRef(listRef)
		self._listRef = listRef
	end

	function self._keyExtractor(item, index: number)
		local info = self:_subExtractor(index)
		return if info then info.key else tostring(index)
	end

	function self._convertViewable(viewable)
		invariant(viewable.index ~= nil, "Received a broken ViewToken")
		local info = self:_subExtractor(viewable.index)
		if not info then
			return nil
		end
		local keyExtractorWithNullableIndex = info.section.keyExtractor
		local keyExtractorWithNonNullableIndex
		if self.props.keyExtractor then
			keyExtractorWithNonNullableIndex = self.props.keyExtractor
		else
			keyExtractorWithNonNullableIndex = defaultKeyExtractor
		end

		local key
		if keyExtractorWithNullableIndex ~= nil then
			key = keyExtractorWithNullableIndex(viewable.item, info.index)
		else
			key = keyExtractorWithNonNullableIndex(
				viewable.item,
				if info.index == nil then 1 else info.index
			)
		end

		return Object.assign({}, viewable, { index = info.index, key = key, section = info.section })
	end

	function self._onViewableItemsChanged(ref)
		local viewableItems, changed = ref.viewableItems, ref.changed
		local onViewableItemsChanged = self.props.onViewableItemsChanged
		if onViewableItemsChanged ~= nil then
			onViewableItemsChanged({
				viewableItems = Array.filter(
					Array.map(viewableItems, self._convertViewable, self),
					Boolean.toJSBoolean
				),
				changed = Array.filter(Array.map(changed, self._convertViewable, self), Boolean.toJSBoolean),
			})
		end
	end

	function self._renderItem(listItemCount: number)
		return function(ref)
			local item, index = ref.item, ref.index
			local info = self:_subExtractor(index)
			if not info then
				return nil
			end
			local infoIndex = info.index
			if infoIndex == nil then
				local section = info.section
				if info.header == true then
					local renderSectionHeader = self.props.renderSectionHeader
					if Boolean.toJSBoolean(renderSectionHeader) then
						return (renderSectionHeader({ section = section }))
					end
					return nil
				end
				local renderSectionFooter = self.props.renderSectionFooter
				if Boolean.toJSBoolean(renderSectionFooter) then
					return (renderSectionFooter({ section = section }))
				end
				return nil
			end

			local renderItem = info.section.renderItem or self.props.renderItem
			local SeparatorComponent = self:_getSeparatorComponent(index, info, listItemCount)
			invariant(renderItem, "no renderItem!")
			return React.createElement(ItemWithSeparator, {
				SeparatorComponent = SeparatorComponent,
				LeadingSeparatorComponent = if infoIndex == 1 then self.props.SectionSeparatorComponent else nil,

				cellKey = info.key,
				index = infoIndex,
				item = item,
				leadingItem = info.leadingItem,
				leadingSection = info.leadingSection,
				prevCellKey = (self:_subExtractor(index - 1) or {}).key,

				setSelfHighlightCallback = self._setUpdateHighlightFor,
				setSelfUpdatePropsCallback = self._setUpdatePropsFor,

				updateHighlightFor = self._updateHighlightFor,
				updatePropsFor = self._updatePropsFor,
				renderItem = renderItem,
				section = info.section,
				trailingItem = info.trailingItem,
				trailingSection = info.trailingSection,
				inverted = Boolean.toJSBoolean(self.props.inverted),
				horizontal = self.props.horizontal,
			})
		end
	end

	function self._updatePropsFor(cellKey: string, value)
		local updateProps = self._updatePropsMap[cellKey]
		if updateProps ~= nil then
			updateProps(value)
		end
	end

	function self._updateHighlightFor(cellKey: string, value: boolean)
		local updateHighlight = self._updateHighlightMap[cellKey]
		if updateHighlight ~= nil then
			updateHighlight(value)
		end
	end

	function self._setUpdateHighlightFor(cellKey: string, updateHighlightFn)
		if updateHighlightFn ~= nil then
			self._updateHighlightMap[cellKey] = updateHighlightFn
		else
			self._updateHighlightMap[cellKey] = nil
		end
	end

	function self._setUpdatePropsFor(cellKey: string, updatePropsFn)
		if updatePropsFn ~= nil then
			self._updatePropsMap[cellKey] = updatePropsFn
		else
			self._updatePropsMap[cellKey] = nil
		end
	end
end

function VirtualizedSectionList:scrollToLocation(params)
	local index = params.itemIndex
	local i = 1
	while i < params.sectionIndex do
		index += self.props.getItemCount(self.props.sections[i].data) + 2
		i += 1
	end
	local viewOffset = params.viewOffset or 0
	if self._listRef == nil then
		return
	end

	if params.itemIndex > 1 and self.props.stickySectionHeadersEnabled then
		local frame = self._listRef.__getFrameMetricsApprox(index - params.itemIndex)
		viewOffset += frame.length
	end
	local toIndexParams = Object.assign({}, params, { viewOffset = viewOffset, index = index })
	self._listRef:scrollToIndex(toIndexParams)
end

function VirtualizedSectionList:getListRef()
	return self._listRef
end

function VirtualizedSectionList:render()
	local _renderItem = self.props.renderItem
	local _sections = self.props.sections
	local passThroughProps = Object.assign({}, self.props, {
		ItemSeparatorComponent = Object.None,
		SectionSeparatorComponent = Object.None,
		renderItem = Object.None,
		renderSectionFooter = Object.None,
		renderSectionHeader = Object.None,
		sections = Object.None,
		stickySectionHeadersEnabled = Object.None,
	})

	local listHeaderOffset = if self.props.ListHeaderComponent then 1 else 0

	local stickyHeaderIndices = if self.props.stickySectionHeadersEnabled then {} else nil

	local itemCount = 0
	for _, section in ipairs(self.props.sections) do
		if stickyHeaderIndices ~= nil then
			table.insert(stickyHeaderIndices, itemCount + listHeaderOffset)
		end

		itemCount += 2
		itemCount += self.props.getItemCount(section.data)
	end
	local renderItem = self._renderItem(itemCount)

	return React.createElement(
		VirtualizedList,
		Object.assign({}, passThroughProps, {
			keyExtractor = self._keyExtractor,
			stickyHeaderIndices = stickyHeaderIndices,
			renderItem = renderItem,
			data = self.props.sections,
			getItem = function(sections_, index)
				return self:_getItem(self.props, sections_, index)
			end,
			getItemCount = function()
				return itemCount
			end,
			onViewableItemsChanged = if self.props.onViewableItemsChanged then self._onViewableItemsChanged else nil,
			ref = self._captureRef,
		})
	)
end

function VirtualizedSectionList:_getItem(props, sections_, index: number)
	if not sections_ then
		return nil
	end
	local itemIdx = index - 1
	local i = 1

	while i <= #sections_ do
		local section = sections_[i]
		local sectionData = section.data
		local itemCount = props.getItemCount(sectionData)
		if itemIdx == 0 or itemIdx == itemCount + 1 then
			return section
		elseif itemCount >= itemIdx then
			return props.getItem(sectionData, itemIdx)
		end
		itemIdx -= itemCount + 2

		i += 1
	end
	return nil
end

function VirtualizedSectionList:_subExtractor(index: number)
	local itemIndex = index

	local ref = self.props
	local getItem = ref.getItem
	local getItemCount = ref.getItemCount
	local keyExtractor = ref.keyExtractor
	local sections = ref.sections

	local i = 1
	while i <= #sections do
		local section = sections[i]
		local sectionData = section.data
		local key = if Boolean.toJSBoolean(section.key) then tostring(section.key) else tostring(i)
		itemIndex -= 1
		if itemIndex > getItemCount(sectionData) + 1 then
			itemIndex -= getItemCount(sectionData) + 1
		elseif itemIndex == 0 then
			return {
				section = section,
				key = key .. ":header",
				index = nil,
				header = true,
				trailingSection = sections[i + 1],
			}
		elseif itemIndex == getItemCount(sectionData) + 1 then
			return {
				section = section,
				key = key .. ":footer",
				index = nil,
				header = false,
				trailingSection = sections[i + 1],
			}
		else
			return {
				section = section,
				key = key .. ":"
					.. tostring((section.keyExtractor or keyExtractor or defaultKeyExtractor)(
						getItem(sectionData, itemIndex),
						itemIndex
					)),
				index = itemIndex,
				leadingItem = getItem(sectionData, itemIndex - 1),
				leadingSection = sections[i - 1],
				trailingItem = getItem(sectionData, itemIndex + 1),
				trailingSection = sections[i + 1],
			}
		end
		i += 1
	end
	return nil
end

function VirtualizedSectionList:_getSeparatorComponent(index: number, info_, listItemCount: number)
	info_ = info_ or self:_subExtractor(index)
	if not info_ then
		return nil
	end

	local ItemSeparatorComponent = Boolean.toJSBoolean(info_.section.ItemSeparatorComponent)
		and info_.section.ItemSeparatorComponent
		or self.props.ItemSeparatorComponent
	local SectionSeparatorComponent = self.props.SectionSeparatorComponent
	local isLastItemInList = index == listItemCount
	local isLastItemInSection = info_.index == self.props.getItemCount(info_.section.data)
	if SectionSeparatorComponent and isLastItemInSection then
		return SectionSeparatorComponent
	end
	if ItemSeparatorComponent and not isLastItemInSection and not isLastItemInList then
		return ItemSeparatorComponent
	end
	return nil
end

function ItemWithSeparator(props)
	local LeadingSeparatorComponent = props.LeadingSeparatorComponent
	local SeparatorComponent = props.SeparatorComponent
	local cellKey = props.cellKey
	local prevCellKey = props.prevCellKey
	local setSelfHighlightCallback = props.setSelfHighlightCallback
	local updateHighlightFor = props.updateHighlightFor
	local setSelfUpdatePropsCallback = props.setSelfUpdatePropsCallback
	local updatePropsFor = props.updatePropsFor
	local item = props.item
	local index = props.index
	local section = props.section
	local inverted = props.inverted

	local leadingSeparatorHiglighted, setLeadingSeparatorHighlighted = React.useState(false)

	local separatorHighlighted, setSeparatorHighlighted = React.useState(false)

	local leadingSeparatorProps, setLeadingSeparatorProps = React.useState({
		leadingItem = props.leadingItem,
		leadingSection = props.leadingSection,
		section = props.section,
		trailingItem = props.item,
		trailingSection = props.trailingSection,
		LayoutOrder = -1,
	})
	local separatorProps, setSeparatorProps = React.useState({
		leadingItem = props.item,
		leadingSection = props.leadingSection,
		section = props.section,
		trailingItem = props.trailingItem,
		trailingSection = props.trailingSection,
		LayoutOrder = 1,
	})

	React.useEffect(function()
		setSelfHighlightCallback(cellKey, setSeparatorHighlighted)
		setSelfUpdatePropsCallback(cellKey, setSeparatorProps)
		return function()
			setSelfUpdatePropsCallback(cellKey, nil)
			setSelfHighlightCallback(cellKey, nil)
		end
	end, { cellKey, setSelfHighlightCallback, setSeparatorProps, setSelfUpdatePropsCallback })

	local element = props.renderItem({
		item = item,
		index = index,
		section = section,
		separators = {
			highlight = function()
				setLeadingSeparatorHighlighted(true)
				setSeparatorHighlighted(true)
				if prevCellKey ~= nil then
					updateHighlightFor(prevCellKey, true)
				end
			end,
			unhighlight = function()
				setLeadingSeparatorHighlighted(false)
				setSeparatorHighlighted(false)
				if prevCellKey ~= nil then
					updateHighlightFor(prevCellKey, false)
				end
			end,
			updateProps = function(select: string, newProps)
				if select == "leading" then
					if LeadingSeparatorComponent ~= nil then
						setLeadingSeparatorProps(Object.assign({}, leadingSeparatorProps, newProps))
					elseif prevCellKey ~= nil then
						updatePropsFor(prevCellKey, Object.assign({}, leadingSeparatorProps, newProps))
					end
				elseif select == "trailing" and SeparatorComponent ~= nil then
					setSeparatorProps(Object.assign({}, separatorProps, newProps))
				end
			end,
		},
	})

	local leadingSeparator = LeadingSeparatorComponent ~= nil and React.createElement(
		LeadingSeparatorComponent,
		Object.assign({ highlighted = leadingSeparatorHiglighted }, leadingSeparatorProps)
	)
	local separator = SeparatorComponent ~= nil and React.createElement(
		SeparatorComponent,
		Object.assign({ highlighted = separatorHighlighted }, separatorProps)
	)

	if leadingSeparator or separator then
		return (React.createElement(
			View,
			{
				Size = if props.horizontal then UDim2.new(0, 0, 1, 0) else UDim2.new(1, 0, 0, 0),
				AutomaticSize = if props.horizontal then Enum.AutomaticSize.X else Enum.AutomaticSize.Y,
			},
			React.createElement("UIListLayout", {
				SortOrder = Enum.SortOrder.LayoutOrder,
				FillDirection = if props.horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical,
			}),
			if inverted == false then leadingSeparator else separator,
			element,
			if inverted == false then separator else leadingSeparator
		))
	end
	return element
end

return VirtualizedSectionList