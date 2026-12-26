local EditProfileBackground = script:FindFirstAncestor("EditProfileBackground")
local parent = EditProfileBackground.Parent
local React = require(parent.React)
local AvatarCrossfadeTimeline = require(script.Parent.AvatarCrossfadeTimeline)

local RunService = game:GetService("RunService")

local function useAvatarCrossfade(data)
	local runService = data.runService or RunService
	local isRevealed = data.isRevealed
	local isReducedMotion = data.isReducedMotion

	local avatarTransparency, setAvatarTransparency = React.useBinding(1)
	local standInTransparency, setStandInTransparency = React.useBinding(1)
	local isStandInShown, setIsStandInShown = React.useState(true)
	local ref = React.useRef(0)
	local ref2 = React.useRef(nil)

	React.useEffect(function()
		if isRevealed then
			if ref2.current == nil then
				ref2.current = ref.current
			end
		else
			ref.current = 0
			ref2.current = nil
			setAvatarTransparency(1)
			setIsStandInShown(true)
		end

		local renderSteppedConnection
		renderSteppedConnection = runService.RenderStepped:Connect(function(dt: number)
			ref.current += dt
			local sample = AvatarCrossfadeTimeline.sample(ref.current, ref2.current, isReducedMotion)
			setAvatarTransparency(sample.avatarTransparency)
			setStandInTransparency(sample.standInTransparency)
			if sample.isSettled then
				renderSteppedConnection:Disconnect()
				setIsStandInShown(false)
			end
		end)
		return function()
			renderSteppedConnection:Disconnect()
		end
	end, { isRevealed, isReducedMotion, runService })

	return {
		avatarTransparency = avatarTransparency,
		standInTransparency = standInTransparency,
		isStandInShown = isStandInShown,
	}
end

return useAvatarCrossfade