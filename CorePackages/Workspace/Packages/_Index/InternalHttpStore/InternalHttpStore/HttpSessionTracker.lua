local HttpSessionTracker = {}

local count = 0

function HttpSessionTracker.currentSession()
	return count
end

function HttpSessionTracker.cancelAll()
	count += 1
end

return HttpSessionTracker