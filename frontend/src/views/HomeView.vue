<template>
  <h1>No home</h1>
</template>

<script setup lang="ts">
import router from '@/router';
import { onMounted } from 'vue';

onMounted(async () => {
  await router.push('/login')
})

</script>
