-- Optimizador gráfico extremo + FPS en pantalla (solo local)
-- Para celulares débiles - reduce lag drásticamente
-- Advertencia: hace que el juego se vea muy feo/simple (sin texturas, efectos, sombras, etc.)

local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local Debris = game:GetService("Debris")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()

-- =============================================
-- 1. Desactivar sombras globales (lo máximo posible)
-- =============================================
Lighting.GlobalShadows = false
Lighting.Brightness = 2       -- compensa un poco la oscuridad
Lighting.EnvironmentDiffuseScale = 0
Lighting.EnvironmentSpecularScale = 0
Lighting.ShadowSoftness = 0

-- Forzar tecnología de iluminación más ligera (si el juego lo permite)
pcall(function()
    Lighting.Technology = Enum.Technology.Voxel     -- o Compatibility si Voxel no existe
end)

-- =============================================
-- 2. Quitar agua / Terrain water (si existe)
-- =============================================
if Workspace.Terrain then
    Workspace.Terrain.WaterWaveSize = 0
    Workspace.Terrain.WaterWaveSpeed = 0
    Workspace.Terrain.WaterReflectance = 0
    Workspace.Terrain.WaterTransparency = 1
end

-- Ocultar partes de agua si son Parts normales
for _, obj in ipairs(Workspace:GetDescendants()) do
    if obj:IsA("BasePart") and obj.Material == Enum.Material.Water then
        obj.Transparency = 1
        obj.CanCollide = false   -- opcional, si no necesitas colisión
    end
end

-- =============================================
-- 3. Eliminar efectos VFX (particles, beams, trails, etc.)
-- =============================================
local function disableVFX(obj)
    if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") 
    or obj:IsA("Sparkles") or obj:IsA("Fire") or obj:IsA("Smoke") 
    or obj:IsA("BloomEffect") or obj:IsA("BlurEffect") 
    or obj:IsA("ColorCorrectionEffect") or obj:IsA("DepthOfFieldEffect") 
    or obj:IsA("SunRaysEffect") then
        obj.Enabled = false
        -- obj:Destroy()   -- más agresivo, pero puede romper cosas
    end
    
    if obj:IsA("Texture") or obj:IsA("Decal") then
        obj.Transparency = 1
    end
end

-- Recorrer todo y desactivar
for _, obj in ipairs(Workspace:GetDescendants()) do
    disableVFX(obj)
end

Workspace.DescendantAdded:Connect(disableVFX)

-- =============================================
-- 4. Quitar texturas y poner material simple (para todos visualmente)
-- =============================================
local function simplifyPart(part)
    if part:IsA("BasePart") or part:IsA("MeshPart") then
        part.Material = Enum.Material.SmoothPlastic
        part.Reflectance = 0
        part.Transparency = math.max(part.Transparency, 0) -- no transparente si no era
        
        -- Ropa / accesorios (intenta hacerlos invisibles o simples)
        if part.Parent and (part.Parent:IsA("Accessory") or part.Parent.Name == "Clothing") then
            part.Transparency = 1
        end
    end
end

for _, part in ipairs(Workspace:GetDescendants()) do
    simplifyPart(part)
end

-- =============================================
-- 5. Eliminar Debris / SmallDebris (acumulación de basura)
-- =============================================
-- Esto es muy agresivo - borra lo que DebrisService está limpiando
local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall

setreadonly(mt, false)

mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    
    if method == "AddItem" and (self == Debris or self.Name == "SmallDebris") then
        local args = {...}
        if typeof(args[1]) == "Instance" then
            args[1]:Destroy()   -- destruye inmediatamente en vez de esperar
            return
        end
    end
    
    return oldNamecall(self, ...)
end)

setreadonly(mt, true)

-- =============================================
-- 6. Reducir render distance (StreamingEnabled si existe)
-- =============================================
pcall(function()
    Workspace.StreamingMinRadius = 50
    Workspace.StreamingTargetRadius = 100
end)

-- =============================================
-- 7. Mostrar FPS en pantalla
-- =============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = player:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

local TextLabel = Instance.new("TextLabel")
TextLabel.Size = UDim2.new(0, 120, 0, 40)
TextLabel.Position = UDim2.new(0, 10, 0, 10)
TextLabel.BackgroundTransparency = 0.6
TextLabel.BackgroundColor3 = Color3.fromRGB(0,0,0)
TextLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
TextLabel.TextScaled = true
TextLabel.Font = Enum.Font.Code
TextLabel.Parent = ScreenGui

local frames = 0
local lastTime = tick()

RunService.RenderStepped:Connect(function()
    frames = frames + 1
end)

spawn(function()
    while true do
        wait(1)
        local now = tick()
        local delta = now - lastTime
        local fps = math.floor(frames / delta + 0.5)
        
        TextLabel.Text = "FPS: " .. fps
        frames = 0
        lastTime = now
        
        -- Color según rendimiento
        if fps >= 50 then
            TextLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        elseif fps >= 30 then
            TextLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
        else
            TextLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
        end
    end
end)

print("Optimizador extremo activado! FPS debería subir bastante en celular débil.")
