return function(list): boolean
	if not list then
		return false
	end

	return (table.find(list, "WhoCanChatWithMeInApp") or table.find(list, "WhoCanGroupChatWithMeInApp") or table.find(list, "WhoCanOneOnOnePartyWithMe") or table.find(list, "WhoCanGroupPartyWithMe")) ~= nil
end