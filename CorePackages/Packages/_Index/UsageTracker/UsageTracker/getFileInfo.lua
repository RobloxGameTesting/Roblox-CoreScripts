local CoreScriptSyncService = game:GetService("CoreScriptSyncService")

local function getFileInfo(text: string, pattern: string?, flag: boolean?)
	local Game = game
	for _, childName in string.split(text, ".") do
		if Game == nil then
			break
		end
		Game = Game:FindFirstChild(childName)
	end

	if typeof(Game) ~= "Instance" or not Game:IsA("ModuleScript") then
		warn("path led to non-ModuleScript:", text, Game.ClassName)
		Game = nil
	end

	local scriptFilePath
	if Game then
		scriptFilePath = CoreScriptSyncService:GetScriptFilePath(Game)
		if pattern then
			local start, finish = string.find(scriptFilePath, pattern, 1, true)
			if start then
				scriptFilePath = string.sub(scriptFilePath, if flag then start else finish + 1)
			end
		end
	end

	return Game, scriptFilePath
end

return getFileInfo