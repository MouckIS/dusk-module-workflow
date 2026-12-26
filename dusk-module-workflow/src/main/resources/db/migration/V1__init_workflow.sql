-- DuskMS workflow 模块基线迁移脚本
-- Flowable 的 ACT_* 表由引擎管理；本脚本只创建工作流服务库所需的框架公共表。

-- =============================================================================
-- 框架公共表（每个模块独立库都需要）
-- =============================================================================

create table if not exists sys_id_worker
(
    id               varchar(255) not null,
    last_update_time timestamp,
    module           varchar(255),
    version          int4         not null,
    primary key (id)
);

create table if not exists sys_id_worker_detail
(
    id               varchar(255) not null,
    data_center_id   int8         not null,
    ip               varchar(255),
    last_update_time timestamp,
    port             varchar(255),
    worker_id        int8         not null,
    module_info_id   varchar(255) not null,
    primary key (id)
);

alter table if exists sys_id_worker drop constraint if exists UKtfprp4oo4dr3qoporhmdqrjf5;
alter table if exists sys_id_worker
    add constraint UKtfprp4oo4dr3qoporhmdqrjf5 unique (module);

alter table if exists sys_id_worker_detail drop constraint if exists FKdwtwtfb7amk1d96pgmknau460;
alter table if exists sys_id_worker_detail
    add constraint FKdwtwtfb7amk1d96pgmknau460 foreign key (module_info_id) references sys_id_worker;

create table if not exists public.undo_log
(
    id            SERIAL       NOT NULL,
    branch_id     BIGINT       NOT NULL,
    xid           VARCHAR(100) NOT NULL,
    context       VARCHAR(128) NOT NULL,
    rollback_info BYTEA        NOT NULL,
    log_status    INT          NOT NULL,
    log_created   TIMESTAMP(0) NOT NULL,
    log_modified  TIMESTAMP(0) NOT NULL,
    CONSTRAINT pk_undo_log PRIMARY KEY (id),
    CONSTRAINT ux_undo_log UNIQUE (xid, branch_id)
);

CREATE SEQUENCE IF NOT EXISTS undo_log_id_seq INCREMENT BY 1 MINVALUE 1;

create table if not exists sys_local_message
(
    id                 int8         not null,
    create_id          int8,
    create_time        timestamp    not null,
    dr                 int4,
    last_modify_id     int8,
    last_modify_time   timestamp,
    tenant_id          int8,
    version            int4,
    message_id         varchar(64)  not null,
    topic              varchar(255) not null,
    tag                varchar(64)  not null,
    biz_key            varchar(320),
    message_key        varchar(255),
    payload_type       varchar(512) not null,
    payload            text         not null,
    headers            text,
    trace_id           varchar(64),
    status             varchar(16)  not null,
    attempts           int4         not null default 0,
    next_retry_at      timestamp,
    lease_owner        varchar(128),
    lease_until        timestamp,
    broker_msg_id      varchar(128),
    broker_status      varchar(64),
    last_error         varchar(1000),
    sent_at            timestamp,
    primary key (id)
);

create unique index if not exists uk_local_message_message_id
    on sys_local_message (message_id);
create index if not exists index_local_message_status_retry
    on sys_local_message (status, next_retry_at);
create index if not exists index_local_message_tag_time
    on sys_local_message (tag, create_time);
