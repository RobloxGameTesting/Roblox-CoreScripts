return function(p)
	return function(key, p2)
		local event = p.eventList[key]
		p.diagImpl:reportStats(event.name, p2.loadingTime)
	end
end