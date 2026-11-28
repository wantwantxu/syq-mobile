<script setup>
import { appState } from '../stores/appState'
</script>

<template>
  <div id="toast-box" :class="{ show: appState.toast.visible }">{{ appState.toast.message }}</div>
</template>
