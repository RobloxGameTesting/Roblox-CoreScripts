local ReplicatedFirst = game:GetService("ReplicatedFirst")

local function isRemoved()
	return ReplicatedFirst:IsDefaultLoadingGuiRemoved()
end

local function subscribeRemoved(onDefaultLoadingGuiRemoved)
	local defaultLoadingGuiRemovedConnection = ReplicatedFirst.DefaultLoadingGuiRemoved:Connect(onDefaultLoadingGuiRemoved)
	return function()
		defaultLoadingGuiRemovedConnection:Disconnect()
	end
end

return {
	isRemoved = isRemoved,
	subscribeRemoved = subscribeRemoved,
}