local showPinExperienceResult = require(script.Parent.showPinExperienceResult)

local function pinExperienceAndNotify(p, p2, p3: string, callback, p4)
	local v = p4 or game:GetService("PinShortcutService")

	local onPinExperienceCompletedConnection

	onPinExperienceCompletedConnection = v.OnPinExperienceCompleted:Connect(
		function(p, p5: number, p6: number, p7: string)
			if onPinExperienceCompletedConnection then
				onPinExperienceCompletedConnection:Disconnect()
				onPinExperienceCompletedConnection = nil
			end

			local shouldShowLuaNotificationOnPinExperienceCompleted = false
			pcall(function()
				shouldShowLuaNotificationOnPinExperienceCompleted = v:ShouldShowLuaNotificationOnPinExperienceCompleted()
			end)
			if not shouldShowLuaNotificationOnPinExperienceCompleted then
				return
			end

			showPinExperienceResult(callback, p, p7, {
				onViewShortcut = if v:IsRevealPinnedExperienceAvailable()
					then function()
						pcall(function()
							v:RevealPinnedExperience(p5)
						end)
					end
					else nil,

				onRetry = function()
					pinExperienceAndNotify(p5, p6, p7, callback, v)
				end,
			})
		end
	)

	local success = pcall(function()
		v:PinExperience(p, p2, p3)
	end)
	if not success and onPinExperienceCompletedConnection then
		onPinExperienceCompletedConnection:Disconnect()
		onPinExperienceCompletedConnection = nil
	end
end

return pinExperienceAndNotify