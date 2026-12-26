local SessionService = game:GetService("SessionService")

return {
	setPlayIntent = function(playIntent: string)
		if not SessionService:SessionExists("level2a") then
			return
		end
		SessionService:SetMetadata("level2a", "playIntentId", playIntent)
	end,
}