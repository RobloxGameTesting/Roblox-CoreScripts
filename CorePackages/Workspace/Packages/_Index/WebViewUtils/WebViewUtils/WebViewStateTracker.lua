local WebViewStateTracker = {}

local result
local result2

local isOpen = false

local webViewMetadata

local function defaultClock(): number
	return os.clock()
end

local fn = defaultClock

function WebViewStateTracker._setClockForTesting(callback)
	fn = callback
end

function WebViewStateTracker.markClosed()
	if isOpen or result == nil then
		result = fn()
	end
	isOpen = false
	webViewMetadata = nil
end

function WebViewStateTracker.updateMetadata(url: string, title: string?, isVisible: boolean?, hasBackButton: boolean?)
	webViewMetadata = {
		url = url,
		title = title,
		isVisible = isVisible,
		hasBackButton = hasBackButton,
	}
end

function WebViewStateTracker.markOpen(url: string, title: string?, isVisible: boolean?, hasBackButton: boolean?)
	if not isOpen or result2 == nil then
		result2 = fn()
	end
	isOpen = true
	WebViewStateTracker.updateMetadata(url, title, isVisible, hasBackButton)
end

function WebViewStateTracker.isOpen()
	return isOpen
end

function WebViewStateTracker.wasLastClosed()
	if result == nil then
		return -1
	end

	return fn() - result
end

function WebViewStateTracker.getOpenDuration()
	if result2 == nil then
		return -1
	end

	return fn() - result2
end

function WebViewStateTracker.wasClosedWithin(x: number): boolean
	if result == nil then
		return false
	end

	return fn() - result <= x
end

function WebViewStateTracker.isOpenNoLongerThan(flag: boolean, p: number)
	if not flag then
		return isOpen
	end

	if result2 == nil or isOpen and fn() - result2 >= p then
		return false
	end

	return isOpen
end

function WebViewStateTracker.getWebViewMetadata()
	return webViewMetadata
end

return WebViewStateTracker