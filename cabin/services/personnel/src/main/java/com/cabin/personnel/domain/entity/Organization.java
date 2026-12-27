package com.cabin.personnel.domain.entity;

import jakarta.persistence.*;

@Entity
@Table(name="organizations")
public class Organization {
    @Id public String orgId;
    public String parentId;
    public String orgName;
    public String orgType;
    @Version public Long version;
}
