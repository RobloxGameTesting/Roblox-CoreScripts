-- 9 of 9 functions are the same as in VirtualizedList 1.6.3 (jsdotlua/virtualized-list-lua, MIT) and take their names from there

local srcWorkspace = script.Parent.Parent
local Packages = srcWorkspace.Parent
local LuauPolyfill = require(Packages.LuauPolyfill)
local Boolean = LuauPolyfill.Boolean
local Object = LuauPolyfill.Object

local exports = {}

local Platform = { OS = "roblox" }
local React = require(Packages.React)

local VirtualizedSectionList = require(script.Parent.VirtualizedSectionList)

local ScrollViewModule = require(srcWorkspace.Components.ScrollView.ScrollView)

local SectionList = React.PureComponent:extend("SectionList")

function SectionList:init(props)
	self.props = props
	function self._captureRef(wrapperListRef)
		self._wrapperListRef = wrapperListRef
	end
end

function SectionList:scrollToLocation(params)
	if self._wrapperListRef ~= nil then
		self._wrapperListRef:scrollToLocation(params)
	end
end

function SectionList:recordInteraction()
	local listRef = if self._wrapperListRef then self._wrapperListRef:getListRef() else self._wrapperListRef
	if listRef then
		listRef:recordInteraction()
	end
end

function SectionList:flashScrollIndicators()
	local listRef = if self._wrapperListRef then self._wrapperListRef:getListRef() else self._wrapperListRef
	if listRef then
		listRef:flashScrollIndicators()
	end
end

function SectionList:getScrollResponder()
	local listRef = if self._wrapperListRef then self._wrapperListRef:getListRef() else self._wrapperListRef
	if Boolean.toJSBoolean(listRef) then
		return listRef:getScrollResponder()
	end
	return nil
end

function SectionList:getScrollableNode()
	local listRef = if self._wrapperListRefthen then self._wrapperListRef:getListRef() else self._wrapperListRef
	if Boolean.toJSBoolean(listRef) then
		return listRef:getScrollableNode()
	end
	return nil
end

function SectionList:setNativeProps(props)
	local listRef = if self._wrapperListRef then self._wrapperListRef:getListRef() else self._wrapperListRef
	if Boolean.toJSBoolean(listRef) then
		listRef:setNativeProps(props)
	end
end

function SectionList:render()
	local _stickySectionHeadersEnabled = self.props.stickySectionHeadersEnabled
	local restProps = Object.assign({}, self.props, { stickySectionHeadersEnabled = Object.None })
	local stickySectionHeadersEnabled = _stickySectionHeadersEnabled ~= nil and _stickySectionHeadersEnabled

	return React.createElement(
		VirtualizedSectionList,
		Object.assign({}, restProps, {
			stickySectionHeadersEnabled = stickySectionHeadersEnabled,
			ref = self._captureRef,
			getItemCount = function(list)
				return #list
			end,
			getItem = function(dict, key)
				return dict[key]
			end,
		})
	)
end
exports.default = SectionList
return exports