package com.cabin.personnel.infrastructure.repository;

import com.cabin.personnel.domain.entity.Organization;
import org.springframework.data.jpa.repository.JpaRepository;

public interface Organizations extends JpaRepository<Organization,String> {}
