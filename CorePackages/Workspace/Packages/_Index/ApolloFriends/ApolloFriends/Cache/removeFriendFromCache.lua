local function removeFriendFromCache(p, p2)
	local id = p.cache:identify({
		__typename = "Friend",
		id = p2.userId,
		targetUserId = p2.targetUserId,
	})
	p.cache:evict({ id = id })
	p.cache:gc()
end

return removeFriendFromCache