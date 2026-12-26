local HttpCanceller = {}

local count = 0

function HttpCanceller.currentSession()
	return count
end

function HttpCanceller.cancel()
	count += 1
end

return HttpCanceller