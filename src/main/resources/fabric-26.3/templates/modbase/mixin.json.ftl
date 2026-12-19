<#assign mixins = ['LivingEntityMixin', 'PlayerMixin', 'ItemStackMixin', 'BlockItemMixin', 'BoneMealItemMixin', 'CommandsMixin', 'ExperienceOrbMixin']>
<#assign client_mixins = []>
<#if fragments != null && fragments.mixin != null>
<#list fragments.mixin as mixin>
    <#if mixin?starts_with("cmix")>
        <#assign client_mixins = client_mixins + [mixin?replace("cmix", "")]>
    <#else>
        <#assign mixins = mixins + [mixin]>
    </#if>
</#list>
</#if>
{
  "required": true,
  "package": "${package}.mixin",
  "compatibilityLevel": "JAVA_25",
  "refmap": "${modid}.refmap.json",
  "mixins": [
	<#list mixins as mixin>"${mixin}"<#sep>,</#list>
  ],
  "client": [
	<#list client_mixins as mixin>"${mixin}"<#sep>,</#list>
  ],
  "injectors": {
    "defaultRequire": 1
  },
  "minVersion": "0.8.4"
}
