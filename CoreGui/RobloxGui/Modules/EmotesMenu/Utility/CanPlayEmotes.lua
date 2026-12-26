local Players = game:GetService("Players")

local localPlayer = Players.LocalPlayer
if not localPlayer then
	Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
	localPlayer = Players.LocalPlayer
end

local CanPlayEmotes = {
	Value = false,
	ChangedEvent = Instance.new("BindableEvent"),
}

local function getAnimateScript(instance): Instance? -- 3 equivalent calls inferred from this helper
	if not instance then
		return nil
	end

	local animate = instance:FindFirstChild("Animate")
	if animate and animate:IsA("LocalScript") then
		return animate
	end
	if animate and animate:IsA("Script") and animate.RunContext == Enum.RunContext.Client then
		return animate
	end

	return nil
end

local function getPlayEmoteBindable(instance): Instance? -- 3 equivalent calls inferred from this helper
	local animateScript = getAnimateScript(instance) -- inferred equivalent call
	if not animateScript then
		return nil
	end

	local playEmote = animateScript:FindFirstChild("PlayEmote")
	if playEmote and playEmote:IsA("BindableFunction") then
		return playEmote
	end

	return nil
end

local function getCanPlayEmotes(instance): boolean -- 1 equivalent call inferred from this helper
	local playEmoteBindable = getPlayEmoteBindable(instance) -- inferred equivalent call
	return playEmoteBindable ~= nil
end

local childAddedConnection, childAddedConnection2, ancestryChangedConnection

local function disconnectListeners() -- 2 equivalent calls inferred from this helper
	if childAddedConnection then
		childAddedConnection:Disconnect()
		childAddedConnection = nil
	end

	if childAddedConnection2 then
		childAddedConnection2:Disconnect()
		childAddedConnection2 = nil
	end

	if ancestryChangedConnection then
		ancestryChangedConnection:Disconnect()
		ancestryChangedConnection = nil
	end
end

local fn

local function checkUpdate(p) -- 7 equivalent calls inferred from this helper
	local canPlayEmotes = getCanPlayEmotes(p) -- inferred equivalent call
	if CanPlayEmotes.Value ~= canPlayEmotes then
		CanPlayEmotes.Value = canPlayEmotes
		CanPlayEmotes.ChangedEvent:Fire(canPlayEmotes)
	end

	fn(canPlayEmotes, p)
end

local function connectAnimateAddedListener(instance) -- 1 equivalent call inferred from this helper
	if getAnimateScript(instance) then -- inferred equivalent call
		checkUpdate(instance) -- inferred equivalent call
	else
		childAddedConnection = instance.ChildAdded:Connect(function(Script)
			local isLocalScript = Script:IsA("LocalScript")
				or Script:IsA("Script") and Script.RunContext == Enum.RunContext.Client
			if isLocalScript and Script.Name == "Animate" then
				checkUpdate(instance) -- inferred equivalent call
			end
		end)
	end
end

local function connectPlayEmoteAddedListener(instance, animateScript) -- 1 equivalent call inferred from this helper
	if getPlayEmoteBindable(instance) then -- inferred equivalent call
		checkUpdate(instance) -- inferred equivalent call
	else
		childAddedConnection2 = animateScript.ChildAdded:Connect(function(bindableFunction)
			if bindableFunction:IsA("BindableFunction") and bindableFunction.Name == "PlayEmote" then
				checkUpdate(instance) -- inferred equivalent call
			end
		end)
	end
end

local function connectPlayEmoteRemovedListener(ancestor) -- 1 equivalent call inferred from this helper
	local playEmoteBindable = getPlayEmoteBindable(ancestor) -- inferred equivalent call
	if playEmoteBindable then
		ancestryChangedConnection = playEmoteBindable.AncestryChanged:Connect(function(_, parent)
			if not parent or not playEmoteBindable:IsDescendantOf(ancestor) then
				checkUpdate(ancestor) -- inferred equivalent call
			end
		end)
	else
		checkUpdate(ancestor) -- inferred equivalent call
	end
end

fn = function(canPlayEmotes, p)
	disconnectListeners() -- inferred equivalent call

	if not p then
		return
	end

	if canPlayEmotes then
		connectPlayEmoteRemovedListener(p) -- inferred equivalent call
	else
		local animateScript = getAnimateScript(p) -- inferred equivalent call
		if animateScript then
			connectPlayEmoteAddedListener(p, animateScript) -- inferred equivalent call
		else
			connectAnimateAddedListener(p) -- inferred equivalent call
		end
	end
end

local function onCharacterChanged(character) -- 2 equivalent calls inferred from this helper
	disconnectListeners() -- inferred equivalent call
	checkUpdate(character) -- inferred equivalent call
end

localPlayer:GetPropertyChangedSignal("Character"):Connect(function()
	onCharacterChanged(localPlayer.Character) -- inferred equivalent call
end)
onCharacterChanged(localPlayer.Character) -- inferred equivalent call

return CanPlayEmotes