local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local Promise = require(parent.Promise)
local React = require(parent.React)
local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiSharedContent = require(parent.SduiSharedContent)
local SduiVerticalFeed = SduiSharedContent.SduiVerticalFeed
local OptionSelectorFeedContext = require(script.Parent.OptionSelectorFeedContext)

local v = { optionId = nil }

local function isVisible(current): boolean
	local instance = current

	while instance do
		if
			instance:IsA("GuiObject") and not instance.Visible
			or instance:IsA("LayerCollector") and not instance.Enabled
		then
			return false
		end
		instance = instance.Parent
	end
	return current.Parent ~= nil
end

local function SduiOptionSelectorFeed(props)
	local ref = React.useRef(nil)
	local scrollingFrameRef = props.scrollingFrameRef or ref
	local ref2 = React.useRef(false)
	local ref3 = React.useRef(0)
	local ref4 = React.useRef(false)
	local state, setState = React.useState(0)
	local state2, setState2 = React.useState(v)
	local optionId = state2.optionId
	local pendingFeedItems = props.pendingFeedItems
	local flag = pendingFeedItems ~= nil and #pendingFeedItems > 0
	local resetScrollOnSelection = props.resetScrollOnSelection == true
	local sduiContext = props.sduiContext

	React.useLayoutEffect(function()
		ref4.current = true
		return function()
			ref4.current = false
		end
	end, {})

	local activate = React.useCallback(function(callback, optionId: string?)
		if ref2.current then
			return nil
		end
		ref2.current = true
		local success, result = pcall(callback)
		if not success then
			ref2.current = false
			sduiContext.dependencies.logger.reportError(SduiCoreSystem.SduiErrors.SduiErrorType.FailedToExecuteAction, {
				name = SduiCoreSystem.SduiComponentType.OptionSelectorFeed,
				message = SduiCoreSystem.SduiParseHelpers.stringifyValue(result),
			}, sduiContext.appPage)
			return nil
		end
		if not Promise.is(result) then
			ref2.current = false
			return result
		end
		ref3.current += 1
		local current = ref3.current
		if flag and optionId then
			setState2({ optionId = optionId })
		end

		result:andThen(function(p)
			if ref4.current and resetScrollOnSelection and p ~= nil and p ~= false then
				setState(current)
			end
		end, function() end)
		result:finally(function()
			ref2.current = false
			if ref4.current and flag and optionId then
				setState2(v)
			end
		end)
		return result
	end, { resetScrollOnSelection, flag, sduiContext })

	local callback = React.useCallback(function()
		local current = scrollingFrameRef.current
		if current and isVisible(current) then
			current.CanvasPosition = Vector2.zero
		end
	end, { scrollingFrameRef })

	React.useLayoutEffect(function()
		if optionId == nil and state ~= 0 and resetScrollOnSelection and ref3.current == state then
			callback()
		end
	end, { state, resetScrollOnSelection, callback, optionId })

	React.useEffect(function()
		if optionId then
			callback()
		end
	end, { optionId, callback })

	local clone = table.clone(props)
	clone.ownedScrollingFrameRef = ref
	if optionId and flag then
		clone.loadingFeedItems = pendingFeedItems
		clone.onScrollToEnd = nil
		clone.gapAfterFirstFeedItem = props.pendingGapAfterFirstFeedItem
	end
	local value = React.useMemo(function()
		return { activate = activate, pendingOption = optionId }
	end, { activate, optionId })
	return React.createElement(
		OptionSelectorFeedContext.Provider,
		{ value = value },
		React.createElement(SduiVerticalFeed, clone)
	)
end

return React.memo(SduiOptionSelectorFeed)