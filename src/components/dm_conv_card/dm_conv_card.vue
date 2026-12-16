<template>
  <div
    ref="card"
    class="dm-conv-card"
  >
    <div class="heading">
      <div class="title-bar">
        <div class="title-bar-left">
          <div
            v-if="conversation.unread"
            class="unread"
          >
            <span
              class="badge badge-notification"
              role="figure"
              :title="$t('dm_conv.unread_msg')"
              :alt="$t('dm_conv.unread_msg')"
            >
              !
            </span>
            <button
              class="button-unstyled"
              :title="$t('dm_conv.mark_single_read_tooltip')"
              @click.stop.prevent="markRead()"
            >
              <FAIcon
                icon="check"
                class="fa-scale-110 fa-old-padding dm-conv-mark-read"
              />
            </button>
            &nbsp;
          </div>
          <router-link
            :to="{ name: 'dm_conversation', params: {id: conversation.id }}"
            class="dm-conv-card-link"
          >
            <h4>{{ $t('dm_conv.default_name', {id: conversation.id}) }}</h4>
          </router-link>
        </div>
        <div class="title-bar-right">
          <button
            class="button-unstyled button-delete"
            :title="$t('dm_conv.delete_tooltip')"
            @click.stop.prevent="deleteConversation()"
          >
            <FAIcon
              icon="trash-alt"
              class="fa-scale-110 fa-old-padding dm-conv-delete"
            />
          </button>
        </div>
      </div>
    </div>
    <div class="members">
      <UserAvatar
        v-for="user in membersTruncated.users"
        :key="user.id"
        :user="user"
        :compact="compact"
        class="member-avatar"
      />
      <div
        v-if="membersTruncated.truncated"
        class="ellipsis"
      >
        ...
      </div>
    </div>
    <div
      v-if="showLastStatus"
      class="last-message"
    >
      <div class="last-message-title">
        {{ $t('dm_conv.last_message_title') }}:
      </div>
      <Status
        :statusoid="conversation.last_status"
        :compact="true"
        :is-preview="true"
      />
    </div>
    <div
      v-if="showFullControls"
      class="controls"
    >
      <button
        class="btn button-default"
        :title="$t('dm_conv.recipients_edit_mode_button_tooltip')"
        @click.once="$router.push({ name: 'dm-conversation-recipients', params: { id: conversation.id }})"
      >
        {{ $t('dm_conv.recipients_edit_mode_button') }}
      </button>
    </div>
    <teleport to="#modal">
      <confirm-modal
        v-if="showingDeleteConfirmDialogue"
        :title="$t('dm_conv.delete_confirm_title')"
        :confirm-text="$t('dm_conv.delete_confirm_accept_button')"
        :cancel-text="$t('dm_conv.delete_confirm_cancel_button')"
        @accepted="doDeleteConversation"
        @cancelled="hideDeleteConfirmModal"
      >
        {{ $t('dm_conv.delete_confirm', { identifier: conversation.id }) }}
      </confirm-modal>
    </teleport>
  </div>
</template>

<script src="./dm_conv_card.js"></script>

<style lang="scss">
@import '../../_variables.scss';

.dm-conv-card {
  position: relative;
  .heading, .title-bar, .title-bar-left, .members {
    display: flex;
    flex-wrap: nowrap;
    overflow-x: hidden;
    align-items: center;
  }

  .title-bar {
    width: 100%;
    justify-content: space-between;
  }

  .controls {
    text-align: center;
  }

  .members {
    $avatar-margin: 5px;
    margin-top: 5px;
    margin-bottom: 5px;
    margin-left: -$avatar-margin;
    .member-avatar {
      object-fit: contain;
      margin: 0 $avatar-margin;
    }
  }

  .last-message-title {
    font-style: italic;
    color: var(--faint);
  }
}

// Make the whole dm card clickable
.dm-conv-card-link::after {
  content: "";
  position: absolute;
  inset: 0;
}
</style>
