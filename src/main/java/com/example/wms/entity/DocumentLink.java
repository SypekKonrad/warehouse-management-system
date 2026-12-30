package com.example.wms.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(
        name = "document_links",
        uniqueConstraints = @UniqueConstraint(
                name = "uq_doc_link",
                columnNames = {"source_document_id", "target_document_id", "relation_type"}
        )
)
@Getter
@Setter
@NoArgsConstructor
public class DocumentLink {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "source_document_id", nullable = false)
    private Document sourceDocument;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "target_document_id", nullable = false)
    private Document targetDocument;

    @Column(name = "relation_type", nullable = false, length = 30)
    private String relationType;
}