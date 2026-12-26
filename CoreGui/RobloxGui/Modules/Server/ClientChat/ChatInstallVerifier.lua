local Players = game:GetService("Players")
local StarterPlayer = game:GetService("StarterPlayer")

local function waitForChildOfClass(player, className)
	local firstChildOfClass = player:FindFirstChildOfClass(className)
	while not firstChildOfClass or firstChildOfClass.ClassName ~= className do
		firstChildOfClass = player.ChildAdded:Wait()
	end
	return firstChildOfClass
end

local LocalPlayer = Players.LocalPlayer
local firstChildOfClass = waitForChildOfClass(LocalPlayer, "PlayerScripts")
local firstChildOfClass2 = waitForChildOfClass(StarterPlayer, "StarterPlayerScripts")

function VerifyScriptExistence()
	local scriptToVerify = script:WaitForChild("ScriptToVerify")
	local value = scriptToVerify.Value
	if not firstChildOfClass:FindFirstChild(value) then
		local child = firstChildOfClass2:FindFirstChild(value)
		if child then
			local archivable = child.Archivable
			child.Archivable = true
			child:Clone().Parent = firstChildOfClass
			child.Archivable = archivable
		end
	end
end

VerifyScriptExistence()
script:Destroy()