local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Types = require(Package.util.Types)

local Analytics = require(Package.Analytics)

local getFIntUGCValidationPartMaxMass = require(Package.flags.getFIntUGCValidationPartMaxMass)

local function resetPhysicsData(descendants, p)
	local now = tick()

	if not game:GetEngineFeature("EngineResetCollisionFidelity") then
		return false, "EngineResetCollisionFidelity is not enabled"
	end

	local skipPhysicsDataReset = if p.bypassFlags then p.bypassFlags.skipPhysicsDataReset else false

	for _, descendant in descendants do
		local descendants2 = descendant:GetDescendants()
		table.insert(descendants2, 1, descendant)
		for _, part in descendants2 do
			if part:IsA("MeshPart") and not skipPhysicsDataReset then
				local success = pcall(function()
					UGCValidationService:ResetCollisionFidelity(part, part.CollisionFidelity)
				end)
				if not success then
					if p.isServer then
						error("Failed to load mesh data")
					end
					Analytics.reportFailure(
						Analytics.ErrorType.resetPhysicsData_FailedToLoadMesh,
						nil,
						p
					)
					return false, "Failed to load mesh data"
				end

				if part:GetMass() > getFIntUGCValidationPartMaxMass() then
					Analytics.reportFailure(Analytics.ErrorType.resetPhysicsData_LargeMass, nil, p)

					return false, string.format(
						"%s has a mass of %d while the limit is %d.",
						part.Name,
						part:GetMass(),
						getFIntUGCValidationPartMaxMass()
					)
				end
			end
		end
	end

	Analytics.recordScriptTime(script.Name, now, p)
	return true
end

return resetPhysicsData