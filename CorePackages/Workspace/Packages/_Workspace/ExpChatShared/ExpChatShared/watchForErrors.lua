local ExpChatShared = script:FindFirstAncestor("ExpChatShared")
local Analytics = require(ExpChatShared.Analytics)

return function(p, p2, flag)
	p.Error:Connect(function(_, text, p)
		if p == p2 or text and string.find(text, "ExpChat") then
			local text2 = flag and "expChatErrorCountServer" or "expChatErrorCountClient"
			Analytics.reportCounter(text2)
		end
	end)
end