local RunService = game:GetService("RunService")

local function isStudio(): boolean
	return RunService:IsStudio()
end

return isStudio