--made by gwonam, aye bra - https://discord.com/users/384029437584211982
--[[ this is epimetheus public version rewritten
whats changed?
[+] shorter script maybe?
[+] cleaner output maybe?
[+] some bull shit comments i added hope u dont mind
[-] ability to create object after paths discovered
]]

--where else would they put paths if not rs
local rs = game:GetService("ReplicatedStorage")

local paths = {
        ss = "ServerStorage",
        sss = "ServerScriptService",
}

--a lil confess here, i edited this part from ai script
local q = {}

for _, desc in ipairs(rs:GetDescendants()) do
	if desc:IsA("ModuleScript") or desc:IsA("Script") then
		table.insert(q, desc)
	end
end

local function split(s)
	local t = {}
	for part in s:gmatch("[^%.]+") do
		table.insert(t, part)
	end
	return t
end

--copied from epimetheus v4 but pretty much worse / also removed most of paths since im a gatekeeper
--add more paths if wanted
function dig(src)
	local found = {}
	local seen = {}
	local vts = {}
	local vtp = {}

	local function addp(pstr, source, expand)
		if not pstr or pstr == "" or seen[pstr] then return end
		seen[pstr] = true
		table.insert(found, { path = pstr, source = source or "" })
		if expand then
			local parts = split(pstr)
			for i = 2, #parts do
				addp(table.concat(parts, ".", 1, i), "", false)
			end
		end
	end

	local function issvc(name)
		return name == paths.sss or name == paths.ss
	end

	for svc, rest in src:gmatch('(' .. paths.sss .. ')%.([%w_][%w_%.]+)') do
		addp(svc .. "." .. rest, src, true)
	end
	for svc, rest in src:gmatch('(' .. paths.ss .. ')%.([%w_][%w_%.]+)') do
		addp(svc .. "." .. rest, src, true)
	end
	for svc, rest in src:gmatch('game:GetService%("(' .. paths.sss .. ')"%)%.([%w_][%w_%.]+)') do
		addp(svc .. "." .. rest, src, false)
	end
	for svc, rest in src:gmatch('game:GetService%("(' .. paths.ss .. ')"%)%.([%w_][%w_%.]+)') do
		addp(svc .. "." .. rest, src, false)
	end

	for varName, svc in src:gmatch('local%s+([%w_]+)%s*=%s*game:GetService%("([%w_]+)"%)') do
		if issvc(svc) then vts[varName] = svc end
	end
	for varName, svc in src:gmatch('local%s+([%w_]+)%s*=%s*game%.([%w_]+)') do
		if issvc(svc) then vts[varName] = svc end
	end

	for varName, svcv, rest in src:gmatch('local%s+([%w_]+)%s*=%s*([%w_]+)%.([%w_][%w_%.]+)') do
		local base = vts[svcv] or vtp[svcv]
		if base then
			local fpath = base .. "." .. rest
			vtp[varName] = fpath
			if vts[svcv] then vts[varName] = vts[svcv] end
			addp(fpath, "", true)
		end
	end

	for varName, basePath in pairs(vtp) do
		local esc = varName:gsub("([%.%+%-%*%?%[%]%^%$%(%)%%])", "%%%1")
		for rest in src:gmatch(esc .. '%.([%w_][%w_%.]+)') do
			addp(basePath .. "." .. rest, "", true)
		end
	end

	for path in src:gmatch('require%(([%w_%.]+)%)') do
		local parts = split(path)
		local svc = vts[parts[1]] or paths[parts[1]]
		if svc then
			local full = #parts > 1 and (svc .. "." .. table.concat(parts, ".", 2)) or svc
			addp(full, src, #parts > 1)
		elseif vtp[parts[1]] then
			local full = #parts > 1 and (vtp[parts[1]] .. "." .. table.concat(parts, ".", 2)) or vtp[parts[1]]
			addp(full, src, #parts > 1)
		end
	end

	return found
end

--print em out (if u still remember it the (q) is from ai script yk)
for i, mod in ipairs(q) do
	local ok, src = pcall(decompile, mod)
	if ok and type(src) == "string" then
		local hits = dig(src)
		for _, entry in ipairs(hits) do
			print(mod:GetFullName() .. ":" .. entry.path)
		end
	end
	if i % 25 == 0 then
		task.wait()
	end
end

--shoutout to a-lin
--shoutout to alurion (very early version of Epimetheus was edited version of his script)
--shoutout to detoxedbystupidity https://discord.com/users/1567193121555484704 (i skidded his project)
--[[ aye bra
bima — 2:21 PM
hi
Gwonam — 2:25 PM
hi bima
]]
