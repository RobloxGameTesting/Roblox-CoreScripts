game:DefineFastInt("LuaAppRecommendedGamesCount", 6)

return function()
	local luaAppRecommendedGamesCount = game:GetFastInt("LuaAppRecommendedGamesCount")
	if luaAppRecommendedGamesCount > 20 then
		warn("Maximum Recommended Games Fetch Count has exceeded 20: ", luaAppRecommendedGamesCount)
	end
	return luaAppRecommendedGamesCount
end