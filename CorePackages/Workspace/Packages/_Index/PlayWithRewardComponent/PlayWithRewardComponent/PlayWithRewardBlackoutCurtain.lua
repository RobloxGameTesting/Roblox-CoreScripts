local CoreGui = game:GetService("CoreGui")

local PlayWithRewardBlackoutCurtain = {}
local currentPlayWithRewardBlackoutCurtain

function PlayWithRewardBlackoutCurtain.show()
	if currentPlayWithRewardBlackoutCurtain and currentPlayWithRewardBlackoutCurtain.Parent then
		return
	end

	local playWithRewardBlackoutCurtain = Instance.new("ScreenGui")
	playWithRewardBlackoutCurtain.Name = "PlayWithRewardBlackoutCurtain"
	playWithRewardBlackoutCurtain.DisplayOrder = 99
	playWithRewardBlackoutCurtain.IgnoreGuiInset = true

	local blackoutCurtainFrame = Instance.new("Frame")
	blackoutCurtainFrame.Name = "BlackoutCurtainFrame"
	blackoutCurtainFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	blackoutCurtainFrame.BackgroundTransparency = 0
	blackoutCurtainFrame.Size = UDim2.fromScale(1, 1)
	blackoutCurtainFrame.Active = true
	blackoutCurtainFrame.Parent = playWithRewardBlackoutCurtain

	playWithRewardBlackoutCurtain.Parent = CoreGui
	currentPlayWithRewardBlackoutCurtain = playWithRewardBlackoutCurtain
end

function PlayWithRewardBlackoutCurtain.hide()
	if currentPlayWithRewardBlackoutCurtain then
		currentPlayWithRewardBlackoutCurtain:Destroy()
		currentPlayWithRewardBlackoutCurtain = nil
	end
end

return PlayWithRewardBlackoutCurtain