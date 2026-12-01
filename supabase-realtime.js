const publishRealtimeEvent = async (supabase, topic, event, payload) => {
  if (!supabase) return false;
  const channel = supabase.channel(topic, { config: { private: true } });
  try {
    const status = await channel.send({ type: 'broadcast', event, payload });
    if (status !== 'ok') throw new Error(`Realtime broadcast returned ${status}`);
    return true;
  } finally {
    await supabase.removeChannel(channel);
  }
};

const createRealtimePublisher = supabase => ({
  emit(event, payload) {
    void publishRealtimeEvent(supabase, 'app:global', event, payload)
      .catch(error => console.error('Realtime global broadcast failed:', error));
  },
  to(roomId) {
    return {
      emit(event, payload) {
        void publishRealtimeEvent(supabase, `room:${roomId}`, event, payload)
          .catch(error => console.error('Realtime room broadcast failed:', error));
      }
    };
  }
});

module.exports = { createRealtimePublisher, publishRealtimeEvent };
