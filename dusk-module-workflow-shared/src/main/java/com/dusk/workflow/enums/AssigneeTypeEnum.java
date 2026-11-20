package com.dusk.workflow.enums;

import com.dusk.common.core.entity.BaseEnum;

/**
 * @author kefuming
 * @date 2020-07-22 16:01
 */
public enum AssigneeTypeEnum implements BaseEnum {
    /**
     * 指定用户id
     */
    UserId,
    /**
     * 指定角色名称（中文名）
     */
    Role;

    @Override
    public int getValue() {
        return ordinal();
    }

    @Override
    public String getDisplayName() {
        return name();
    }
}
