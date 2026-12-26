local function getBorderlessBubbleChatRenderDistance(p): number
	return math.min(100, p.MaxDistance)
end

return getBorderlessBubbleChatRenderDistance