local InsertService = game:GetService("InsertService")

return {
	loadEmoteAnimation = function(p)
		local success, result = pcall(function()
			return InsertService:LoadAsset(p)
		end)
		if not success then
			error(result, 0)
		end
		local animation = result:FindFirstChildWhichIsA("Animation", true)

		local animationClone = if animation then animation:Clone() else nil
		result:Destroy()
		return animationClone
	end,
}