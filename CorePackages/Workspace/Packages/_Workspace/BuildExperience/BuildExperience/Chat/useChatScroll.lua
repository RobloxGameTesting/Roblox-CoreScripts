local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local chatScroll = require(script.Parent.chatScroll)

local FFlagBuildExperienceChatAccordionScrollAnchor = require(BuildExperience.Flags.FFlagBuildExperienceChatAccordionScrollAnchor)

local function useChatScroll(flag: boolean?)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local ref3 = React.useRef(true)
	local ref4 = React.useRef(true)
	local ref5 = React.useRef(false)
	local ref6 = React.useRef(0)
	local ref7 = React.useRef(false)
	local ref8 = React.useRef(nil)
	local ref9 = React.useRef(false)
	local ref10 = React.useRef(Vector2.zero)
	local ref11 = React.useRef(Vector2.zero)
	local ref12 = React.useRef(nil)
	local ref13 = { current = nil }
	if FFlagBuildExperienceChatAccordionScrollAnchor then
		ref13 = React.useRef(nil)
	end

	local ref14 = React.useRef(nil)

	local callback = React.useCallback(function()
		local current = ref5.current
		if current and not ref9.current and ref8.current ~= nil then
			ref8.current()
		end
		ref9.current = current
	end, {})

	local callback2 = React.useCallback(function()
		local current = ref2.current
		if current then
			current.canvasPosition:Disconnect()
			current.canvasSize:Disconnect()
			current.windowSize:Disconnect()
			ref2.current = nil
		end
		ref13.current = nil
		ref14.current = nil
		ref5.current = false
		ref9.current = false
	end, {})

	local callback3 = React.useCallback(function()
		local current = ref.current
		if current then
			if flag then
				ref10.current = current.AbsoluteCanvasSize
				ref11.current = current.AbsoluteWindowSize
			end
			ref6.current = chatScroll.getDistanceFromBottom(current)
			ref14.current = Vector2.new(current.AbsoluteCanvasSize.Y, current.AbsoluteWindowSize.Y)
			ref3.current = chatScroll.isScrolledToBottom(current)
			ref4.current = chatScroll.isScrolledToTop(current)
			ref5.current = chatScroll.isScrolledNearTop(current)
		end
	end, { flag })

	local callback4 = React.useCallback(function()
		local current = ref.current
		if current ~= nil then
			local refCurrent = ref14.current
			if
				refCurrent ~= nil
				and (refCurrent.X ~= current.AbsoluteCanvasSize.Y or refCurrent.Y ~= current.AbsoluteWindowSize.Y)
			then
				return
			end
		end

		local v = flag
			and current ~= nil
			and (current.AbsoluteCanvasSize ~= ref10.current or current.AbsoluteWindowSize ~= ref11.current)

		local v2 = flag and current ~= nil and current.CanvasPosition == ref12.current
		local refCurrent = ref13.current

		if
			FFlagBuildExperienceChatAccordionScrollAnchor
			and refCurrent ~= nil
			and current ~= nil
			and math.abs(current.CanvasPosition.Y - refCurrent.canvasPositionY) > 0.5
		then
			ref13.current = nil
		end
		callback3()
		if ref7.current and not ref3.current and not v and not v2 then
			ref7.current = false
		end
		callback()
	end, { callback, callback3, flag })

	local isViewportUnderfilled = React.useCallback(function(): boolean
		local current = ref.current
		return current ~= nil and current.AbsoluteCanvasSize.Y <= current.AbsoluteWindowSize.Y
	end, {})

	local callback5 = React.useCallback(function(ancestor): boolean
		local current = ref13.current
		if current == nil then
			return false
		end
		if not current.instance:IsDescendantOf(ancestor) then
			ref13.current = nil
			return false
		end
		local difference = chatScroll.getOffsetInViewport(ancestor, current.instance) - current.offsetY
		if difference == 0 then
			return true
		end
		local canvasPositionY = ancestor.CanvasPosition.Y + difference
		local bottomCanvasPosition = chatScroll.getBottomCanvasPosition(ancestor)
		if canvasPositionY < 0 or canvasPositionY > bottomCanvasPosition then
			ref13.current = nil
			ancestor.CanvasPosition = Vector2.new(0, math.clamp(canvasPositionY, 0, bottomCanvasPosition))
			return true
		end

		current.canvasPositionY = canvasPositionY
		ancestor.CanvasPosition = Vector2.new(0, canvasPositionY)
		return true
	end, {})

	local callback6 = React.useCallback(function()
		local current = ref.current
		if current then
			if not FFlagBuildExperienceChatAccordionScrollAnchor or not callback5(current) then
				chatScroll.syncScrollFromBottom(current, ref6.current)
			end
			callback3()
		end
	end, { callback5, callback3 })

	local callback7 = React.useCallback(function()
		local current = ref.current
		if current then
			current.CanvasPosition = Vector2.new(0, 9007199254740992)
			if flag then
				ref12.current = current.CanvasPosition
				callback3()
			end
		end
	end, { flag, callback3 })

	local scrollToBottomIfNeeded = React.useCallback(function()
		if ref3.current then
			callback6()
		end
	end, { callback6 })

	local captureDistanceFromBottom = React.useCallback(function()
		callback3()
	end, { callback3 })

	local setScrollingFrame = React.useCallback(
		function(current)
			if ref.current == current then
				return
			end

			callback2()
			ref.current = current

			if not current then
				return
			end

			if ref7.current then
				callback7()
			else
				callback3()
				callback6()
				task.defer(callback6)
			end

			local function onScrollViewportChanged() -- 1 equivalent call inferred from this helper
				if ref7.current then
					callback7()
				else
					callback6()
					task.defer(callback6)
				end
				callback3()
				callback()
			end

			local v = onScrollViewportChanged
			if FFlagBuildExperienceChatAccordionScrollAnchor then
				v = function()
					ref13.current = nil
					onScrollViewportChanged() -- inferred equivalent call
				end
			end

			ref2.current = {
				canvasPosition = current:GetPropertyChangedSignal("CanvasPosition")
					:Connect(callback4),
				canvasSize = current:GetPropertyChangedSignal("AbsoluteCanvasSize")
					:Connect(onScrollViewportChanged),
				windowSize = current:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(v),
			}
			callback()
		end,
		{
			callback2,
			callback7,
			callback6,
			callback,
			callback3,
			callback4,
		}
	)

	local anchorToInstance = React.useCallback(function(instance)
		local current = ref.current
		if current == nil or instance == nil or not instance:IsDescendantOf(current) then
			return
		end
		ref7.current = false
		local current2 = {
			instance = instance,
			offsetY = chatScroll.getOffsetInViewport(current, instance),
			canvasPositionY = current.CanvasPosition.Y,
		}
		ref13.current = current2
		task.delay(0.25, function()
			if ref13.current == current2 then
				ref13.current = nil
			end
		end)
	end, {})

	local lockToBottom = React.useCallback(function()
		ref13.current = nil
		ref6.current = 0
		ref3.current = true
		ref7.current = true
		callback7()
	end, { callback7 })

	local captureStickToBottomForSend = React.useCallback(function()
		callback3()
	end, { callback3 })

	local scrollToBottomAfterSend = React.useCallback(function()
		if ref3.current then
			ref13.current = nil
			ref6.current = 0
			callback6()
		end
	end, { callback6 })

	local scrollToBottomUnconditionally = React.useCallback(function()
		ref13.current = nil
		ref6.current = 0
		ref3.current = true
		callback6()
		task.defer(callback6)
	end, { callback6 })

	local setOnScrolledToTop = React.useCallback(function(current)
		ref8.current = current
		ref9.current = false
		task.defer(callback)
	end, { callback })

	React.useEffect(function()
		return callback2
	end, { callback2 })

	return React.useMemo(
		function()
			return {
				setScrollingFrame = setScrollingFrame,
				anchorToInstance = anchorToInstance,
				lockToBottom = lockToBottom,
				scrollToBottomIfNeeded = scrollToBottomIfNeeded,
				captureDistanceFromBottom = captureDistanceFromBottom,
				captureStickToBottomForSend = captureStickToBottomForSend,
				scrollToBottomAfterSend = scrollToBottomAfterSend,
				scrollToBottomUnconditionally = scrollToBottomUnconditionally,
				isViewportUnderfilled = isViewportUnderfilled,
				isAtBottomRef = ref3,
				isAtTopRef = ref4,
				isNearTopRef = ref5,
				setOnScrolledToTop = setOnScrolledToTop,
			}
		end,
		{
			setScrollingFrame,
			anchorToInstance,
			lockToBottom,
			scrollToBottomIfNeeded,
			captureDistanceFromBottom,
			captureStickToBottomForSend,
			scrollToBottomAfterSend,
			scrollToBottomUnconditionally,
			isViewportUnderfilled,
			setOnScrolledToTop,
		}
	)
end

return useChatScroll