package com.philips.rea.rules.example;

import com.philips.rea.model.Observation;
import com.philips.rea.model.Alert;
import com.philips.rea.model.AlertSeverity;
import org.drools.core.impl.InternalKnowledgeBase;
import org.drools.core.impl.KnowledgeBaseFactory;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.kie.api.io.ResourceType;
import org.kie.api.runtime.KieSession;
import org.kie.internal.builder.KnowledgeBuilder;
import org.kie.internal.builder.KnowledgeBuilderFactory;
import org.kie.internal.io.ResourceFactory;

import java.util.Collection;

import static org.junit.jupiter.api.Assertions.*;

/**
 * Unit tests for Example Rule
 * 
 * Tests heart rate monitoring rules using Drools rule engine
 */
public class ExampleRuleTest {

    private KieSession kieSession;

    @BeforeEach
    public void setUp() {
        // Load DRL file and create KIE session
        KnowledgeBuilder kbuilder = KnowledgeBuilderFactory.newKnowledgeBuilder();
        kbuilder.add(ResourceFactory.newClassPathResource("ExampleRule.drl"), ResourceType.DRL);
        
        if (kbuilder.hasErrors()) {
            throw new RuntimeException("DRL compilation errors: " + kbuilder.getErrors());
        }

        InternalKnowledgeBase kbase = KnowledgeBaseFactory.newKnowledgeBase();
        kbase.addPackages(kbuilder.getKnowledgePackages());
        
        kieSession = kbase.newKieSession();
    }

    @Test
    public void testHighHeartRateAlert() {
        // Given: An observation with high heart rate
        Observation obs = new Observation();
        obs.setId("obs-001");
        obs.setParameterCode("HR");
        obs.setValue(120.0);
        obs.setUnit("bpm");

        // When: Insert observation and fire rules
        kieSession.insert(obs);
        int rulesFired = kieSession.fireAllRules();

        // Then: An alert should be generated
        assertTrue(rulesFired > 0, "Rules should have fired");
        
        Collection<Alert> alerts = (Collection<Alert>) kieSession.getObjects(
            obj -> obj instanceof Alert
        );
        
        assertEquals(1, alerts.size(), "One alert should be generated");
        
        Alert alert = alerts.iterator().next();
        assertEquals("High Heart Rate Detected", alert.getTitle());
        assertEquals(AlertSeverity.WARNING, alert.getSeverity());
        assertTrue(alert.getMessage().contains("120"));
    }

    @Test
    public void testLowHeartRateAlert() {
        // Given: An observation with low heart rate
        Observation obs = new Observation();
        obs.setId("obs-002");
        obs.setParameterCode("HR");
        obs.setValue(35.0);
        obs.setUnit("bpm");

        // When: Insert observation and fire rules
        kieSession.insert(obs);
        int rulesFired = kieSession.fireAllRules();

        // Then: A critical alert should be generated
        assertTrue(rulesFired > 0, "Rules should have fired");
        
        Collection<Alert> alerts = (Collection<Alert>) kieSession.getObjects(
            obj -> obj instanceof Alert
        );
        
        assertEquals(1, alerts.size(), "One alert should be generated");
        
        Alert alert = alerts.iterator().next();
        assertEquals("Low Heart Rate Detected", alert.getTitle());
        assertEquals(AlertSeverity.CRITICAL, alert.getSeverity());
        assertTrue(alert.getMessage().contains("35"));
    }

    @Test
    public void testNormalHeartRate() {
        // Given: An observation with normal heart rate
        Observation obs = new Observation();
        obs.setId("obs-003");
        obs.setParameterCode("HR");
        obs.setValue(75.0);
        obs.setUnit("bpm");

        // When: Insert observation and fire rules
        kieSession.insert(obs);
        int rulesFired = kieSession.fireAllRules();

        // Then: No alert should be generated
        assertTrue(rulesFired > 0, "Rules should have fired");
        
        Collection<Alert> alerts = (Collection<Alert>) kieSession.getObjects(
            obj -> obj instanceof Alert
        );
        
        assertEquals(0, alerts.size(), "No alert should be generated for normal heart rate");
    }

    @Test
    public void testBoundaryHighHeartRate() {
        // Given: An observation at the high boundary (101 bpm)
        Observation obs = new Observation();
        obs.setId("obs-004");
        obs.setParameterCode("HR");
        obs.setValue(101.0);
        obs.setUnit("bpm");

        // When: Insert observation and fire rules
        kieSession.insert(obs);
        kieSession.fireAllRules();

        // Then: An alert should be generated
        Collection<Alert> alerts = (Collection<Alert>) kieSession.getObjects(
            obj -> obj instanceof Alert
        );
        
        assertEquals(1, alerts.size(), "Alert should be generated for HR > 100");
        assertEquals(AlertSeverity.WARNING, alerts.iterator().next().getSeverity());
    }

    @Test
    public void testBoundaryLowHeartRate() {
        // Given: An observation at the low boundary (39 bpm)
        Observation obs = new Observation();
        obs.setId("obs-005");
        obs.setParameterCode("HR");
        obs.setValue(39.0);
        obs.setUnit("bpm");

        // When: Insert observation and fire rules
        kieSession.insert(obs);
        kieSession.fireAllRules();

        // Then: A critical alert should be generated
        Collection<Alert> alerts = (Collection<Alert>) kieSession.getObjects(
            obj -> obj instanceof Alert
        );
        
        assertEquals(1, alerts.size(), "Alert should be generated for HR < 40");
        assertEquals(AlertSeverity.CRITICAL, alerts.iterator().next().getSeverity());
    }
}
