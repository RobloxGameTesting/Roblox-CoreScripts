local function getConversationRowHeight(p: number, p2: number, flag: boolean): number
	return p + (if flag then p2 * 2 else 0)
end

return getConversationRowHeight