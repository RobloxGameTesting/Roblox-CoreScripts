return function(p, callback, callback2)
	local storyRoots = p.storyRoots
	local mapStory = p.mapStory

	callback("SHOULD run all stories with no issue", function()
		for _, storyRoot in ipairs(storyRoots) do
			for _, moduleScript in ipairs(storyRoot:GetDescendants()) do
				if moduleScript:IsA("ModuleScript") and moduleScript.Name:find(".story$") then
					callback2("SHOULD mount: " .. moduleScript:GetFullName(), function(p)
						local module = require(moduleScript)
						local result = mapStory(function()
							return module
						end)()

						local _, fn = p.UnitTestHelpers.mountFrame(result)

						fn()
					end)
				end
			end
		end
	end)
end