local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)

local sendSduiFeedItemImpressions = require(SduiSharedContent.Components.sendSduiFeedItemImpressions)

local function overlaps(
	absolutePosition: Vector2,
	position: Vector2,
	absolutePosition2: Vector2,
	absoluteSize: Vector2
): boolean -- 2 equivalent calls inferred from this helper
	return absoluteSize.X > 0
		and absoluteSize.Y > 0
		and position.X > absolutePosition2.X
		and position.Y > absolutePosition2.Y
		and absolutePosition.X < absolutePosition2.X + absoluteSize.X
		and absolutePosition.Y < absolutePosition2.Y + absoluteSize.Y
end

local function isFeedOnScreen(scrollingFrame)
	if scrollingFrame == nil then
		return false
	end

	local absoluteSize = scrollingFrame.AbsoluteSize
	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return false
	end
	local absolutePosition = scrollingFrame.AbsolutePosition
	local position = absolutePosition + absoluteSize

	if not scrollingFrame.Visible then
		return false
	end

	local foundParent
	local parent = scrollingFrame.Parent
	while parent ~= nil do
		if parent:IsA("GuiObject") then
			if not parent.Visible then
				return false
			end

			if parent:IsA("CanvasGroup") and parent.GroupTransparency >= 1 then
				return false
			end

			if
				parent.ClipsDescendants
				and not overlaps(absolutePosition, position, parent.AbsolutePosition, parent.AbsoluteSize) -- inferred equivalent call
			then
				return false
			end
		elseif parent:IsA("LayerCollector") then
			if not parent.Enabled then
				return false
			end
			foundParent = parent
			break
		end
		parent = parent.Parent
	end
	if foundParent == nil then
		return false
	end

	local absoluteSize2 = foundParent.AbsoluteSize
	if absoluteSize2.X <= 0 or absoluteSize2.Y <= 0 then
		return false
	end

	return overlaps(absolutePosition, position, foundParent.AbsolutePosition, absoluteSize2) -- inferred equivalent call
end

local function useSnappingFeedImpressions(current)
	local ref = React.useRef(current)
	ref.current = current

	local ref2 = React.useRef({})
	local ref3 = React.useRef(nil)

	local ref4 = React.useRef(nil)
	local ref5 = React.useRef(nil)
	local ref6 = React.useRef(true)
	local ref7 = React.useRef(nil)

	local callback = React.useCallback(function()
		local current = ref5.current
		if current ~= nil then
			ref5.current = nil
			task.cancel(current)
		end
	end, {})

	local current2 = React.useCallback(function()
		local current = ref3.current
		local refCurrent = ref.current

		if current == nil or ref2.current[current] or refCurrent.feedItems[current] == nil then
			ref3.current = nil
			callback()
			return
		end

		if not isFeedOnScreen(refCurrent.scrollingFrame) then
			if ref5.current == nil then
				ref5.current = task.delay(0.25, function()
					ref5.current = nil
					local current = ref7.current
					if ref6.current and current then
						current()
					end
				end)
			end
			return
		end

		ref3.current = nil
		callback()
		ref2.current[current] = true
		local sduiContext = refCurrent.sduiContext
		sendSduiFeedItemImpressions(
			sduiContext,
			refCurrent.feedItems,
			{ current },
			sduiContext.configKey or sduiContext.appPage
		)
	end, { callback })
	ref7.current = current2

	local ref8 = React.useRef(current.sduiContext.dataUpdatedTimestamp)
	local callback2 = React.useCallback(function(): boolean
		local dataUpdatedTimestamp = ref.current.sduiContext.dataUpdatedTimestamp
		if ref8.current == dataUpdatedTimestamp then
			return false
		end
		ref8.current = dataUpdatedTimestamp
		ref2.current = {}
		return true
	end, {})

	local dataUpdatedTimestamp = current.sduiContext.dataUpdatedTimestamp
	React.useEffect(function()
		if callback2() then
			ref3.current = ref4.current
			current2()
		end
	end, { dataUpdatedTimestamp, callback2, current2 })

	React.useEffect(function()
		ref6.current = true
		return function()
			ref6.current = false
			callback()
		end
	end, { callback })

	return React.useCallback(function(current: number)
		callback2()
		ref4.current = current
		ref3.current = current
		current2()
	end, { current2, callback2 })
end

return useSnappingFeedImpressions