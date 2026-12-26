local HttpService = game:GetService("HttpService")

local function stripMeshFromGltf(json: string): string
	local value = HttpService:JSONDecode(json)

	value.meshes = nil
	value.materials = nil
	value.textures = nil
	value.images = nil
	value.skins = nil

	if value.nodes then
		local nodes = {}
		local nodes2 = {}
		local set = {}

		for i, node in ipairs(value.nodes) do
			if node.name and string.find(node.name, "_Geo$") then
				set[i] = true
			end
		end

		local count = 0
		for i, node in ipairs(value.nodes) do
			if not set[i] then
				node.mesh = nil
				node.skin = nil

				if node.children then
					local children = {}
					for _, child in ipairs(node.children) do
						if not set[child + 1] then
							table.insert(children, child)
						end
					end
					node.children = if #children > 0 then children else nil
				end
				table.insert(nodes, node)
				nodes2[i] = count
				count += 1
			end
		end

		for _, node in ipairs(nodes) do
			if node.children then
				for i, child in ipairs(node.children) do
					local index = child + 1
					if nodes2[index] then
						node.children[i] = nodes2[index]
					end
				end
			end
		end

		if value.animations then
			for _, animation in ipairs(value.animations) do
				if animation.channels then
					for _, channel in ipairs(animation.channels) do
						if channel.target and channel.target.node then
							local index = channel.target.node + 1
							if nodes2[index] then
								channel.target.node = nodes2[index]
							end
						end
					end
				end
			end
		end

		if value.scenes then
			for _, scene in ipairs(value.scenes) do
				if scene.nodes then
					local nodes3 = {}
					for _, node in ipairs(scene.nodes) do
						local index = node + 1
						if nodes2[index] then
							table.insert(nodes3, nodes2[index])
						end
					end
					scene.nodes = nodes3
				end
			end
		end

		value.nodes = nodes
	end

	return HttpService:JSONEncode(value)
end

return stripMeshFromGltf