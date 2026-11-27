<#--
 # This file is part of Fabric-Generator-MCreator.
 # Copyright (C) 2020-2026, Goldorion, opensource contributors
 #
 # Fabric-Generator-MCreator is free software: you can redistribute it and/or modify
 # it under the terms of the GNU General Public License as published by
 # the Free Software Foundation, either version 3 of the License, or
 # (at your option) any later version.
 #
 # Fabric-Generator-MCreator is distributed in the hope that it will be useful,
 # but WITHOUT ANY WARRANTY; without even the implied warranty of
 # MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 # GNU General Public License for more details.
 #
 # You should have received a copy of the GNU General Public License
 # along with Fabric-Generator-MCreator. If not, see <https://www.gnu.org/licenses/>.
-->

<#-- @formatter:off -->
<#include "../procedures.java.ftl">
package ${package};

import java.lang.invoke.MethodHandle;

import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;

public class ${JavaModName} implements ModInitializer {

	public static final Logger LOGGER = LogManager.getLogger(${JavaModName}.class);

	public static final String MODID = "${modid}";

	@Override public void onInitialize() {
		// Start of user code block mod constructor
		// End of user code block mod constructor

		LOGGER.info("Initializing ${JavaModName}");

		<@javacompress>
		<#if w.hasSounds()>${JavaModName}Sounds.load();</#if>
		<#if w.hasItemsInTabs()>${JavaModName}Tabs.load();</#if>
		<#if w.hasVariables()>${JavaModName}Variables.variablesLoad();</#if>
		<#if types.configuredfeatures?has_content>${JavaModName}Features.load();</#if>
		<#if types.particles?has_content>${JavaModName}ParticleTypes.load();</#if>
		<#if types.fluids?has_content>${JavaModName}Fluids.load();</#if>
		<#if types.base_entities?has_content>${JavaModName}Entities.load();</#if>
		<#if types.base_blocks?has_content>${JavaModName}Blocks.load();</#if>
		<#if types.base_blockentities?has_content>${JavaModName}BlockEntities.load();</#if>
		<#if types.blocks?filter(e -> e.isSign())?size != 0>${JavaModName}WoodTypes.load();</#if>
		<#if types.attributes?has_content>${JavaModName}Attributes.load();</#if>
		<#if types.base_items?has_content>${JavaModName}Items.load();</#if>
		<#if types.biomes?filter(e -> e.hasVines() || e.hasFruits())?size != 0>${JavaModName}BiomeDecorators.load();</#if>
		<#if types.biomes?filter(e -> e.spawnBiome || e.spawnInCaves || e.spawnBiomeNether)?size != 0>${JavaModName}Biomes.load();</#if>
		<#if types.dimensions?filter(e -> e.hasDimensionTriggers() || e.enablePortal)?size != 0>${JavaModName}Dimensions.load();</#if>
		<#if types.guis?has_content>${JavaModName}Menus.load();</#if>
		<#if types.villagerprofessions?has_content>${JavaModName}VillagerProfessions.load();</#if>
		<#if types.itemextensions?filter(e -> (e.compostLayerChance gt 0) || e.enableFuel)?size != 0>${JavaModName}ItemExtensions.load();</#if>
		<#if types.itemextensions?filter(e -> e.hasDispenseBehavior)?size != 0 || types.specialentities?has_content>${JavaModName}DispenseBehaviors.load();</#if>
		<#if types.potioneffects?has_content>${JavaModName}MobEffects.load();</#if>
		<#if types.potions?has_content>${JavaModName}Potions.load();</#if>
		<#if types.gamerules?has_content>${JavaModName}GameRules.load();</#if>
		<#if types.commands?filter(e -> e.type != "CLIENTSIDE")?size != 0>${JavaModName}Commands.load();</#if>
		<#if types.procedures?filter(e -> !e.procedurexml?contains('no_ext_trigger'))?size != 0>${JavaModName}Procedures.load();</#if>
		<#if types.keybinds?has_content>${JavaModName}KeyMappingsServer.serverLoad();</#if>
		<#if types.stats?has_content>${JavaModName}Stats.registerStats();</#if>
		</@javacompress>

		tick();

		// Start of user code block mod init
		// End of user code block mod init
	}

	// Start of user code block mod methods
	// End of user code block mod methods

	<#-- Wait procedure block support below -->
	private static final Queue<IntObjectPair<Runnable>> workToBeScheduled = new ConcurrentLinkedQueue<>();
	private static final PriorityQueue<TickTask> workQueue = new PriorityQueue<>(Comparator.comparingInt(TickTask::getTick));

	public static void queueServerWork(int delay, Runnable action) {
		workToBeScheduled.add(new IntObjectImmutablePair<>(delay, action));
	}

	private void tick() {
		ServerTickEvents.END_SERVER_TICK.register((server) -> {
            int currentTick = server.getTickCount();

            IntObjectPair<Runnable> work;
            while ((work = workToBeScheduled.poll()) != null) {
                workQueue.add(new TickTask(currentTick + work.leftInt(), work.right()));
            }

            while (!workQueue.isEmpty() && currentTick >= workQueue.peek().getTick()) {
                workQueue.poll().run();
            }
		});
	}

	<#-- Client side player query support below, we use method handles for this -->
	private static Object minecraft;
	private static MethodHandle playerHandle;
	@Nullable public static Player clientPlayer() {
		if (FabricLoader.getInstance().getEnvironmentType() == EnvType.CLIENT) {
			try {
				<#-- Lazy initialize and cache the Minecraft instance and player handle -->
				if (minecraft == null || playerHandle == null) {
					Class<?> minecraftClass = Class.forName("net.minecraft.client.Minecraft");
					minecraft = MethodHandles.publicLookup().findStatic(minecraftClass, "getInstance", MethodType.methodType(minecraftClass)).invoke();
					playerHandle = MethodHandles.publicLookup().findGetter(minecraftClass, "player", Class.forName("net.minecraft.client.player.LocalPlayer"));
				}
				return (Player) playerHandle.invoke(minecraft);
			} catch (Throwable e) {
				LOGGER.error("Failed to get client player", e);
				return null;
			}
		} else {
			return null;
		}
	}
}
<#-- @formatter:on -->