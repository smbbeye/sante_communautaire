import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/medicament.dart';
import '../providers/medicament_provider.dart';

class NouveauRappelScreen extends StatefulWidget {
  const NouveauRappelScreen({super.key});

  @override
  State<NouveauRappelScreen> createState() => _NouveauRappelScreenState();
}

class _NouveauRappelScreenState extends State<NouveauRappelScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _dosageController = TextEditingController();
  final _dureeController = TextEditingController(text: '7');
  TimeOfDay? _heureSelectionnee;
  bool _enEnvoi = false;

  @override
  void dispose() {
    _nomController.dispose();
    _dosageController.dispose();
    _dureeController.dispose();
    super.dispose();
  }

  Future<void> _choisirHeure() async {
    final heure = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 8, minute: 0));
    if (heure != null) setState(() => _heureSelectionnee = heure);
  }

  Future<void> _valider() async {
    if (!_formKey.currentState!.validate()) return;
    if (_heureSelectionnee == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choisissez une heure de prise.')),
      );
      return;
    }

    setState(() => _enEnvoi = true);
    final heureTexte =
        '${_heureSelectionnee!.hour.toString().padLeft(2, '0')}:${_heureSelectionnee!.minute.toString().padLeft(2, '0')}';

    await context.read<MedicamentProvider>().ajouter(Medicament(
          nom: _nomController.text.trim(),
          dosage: _dosageController.text.trim(),
          heure: heureTexte,
          dateDebut: DateTime.now(),
          dureeJours: int.tryParse(_dureeController.text.trim()) ?? 7,
        ));

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau rappel')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nomController,
              decoration: const InputDecoration(labelText: 'Nom du médicament', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dosageController,
              decoration: const InputDecoration(labelText: 'Dosage (ex: 500mg)', border: OutlineInputBorder()),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _dureeController,
              decoration: const InputDecoration(labelText: 'Durée du traitement (jours)', border: OutlineInputBorder()),
              keyboardType: TextInputType.number,
              validator: (v) => (v == null || int.tryParse(v) == null) ? 'Nombre invalide' : null,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(_heureSelectionnee == null
                  ? 'Choisir une heure de prise'
                  : _heureSelectionnee!.format(context)),
              trailing: const Icon(Icons.access_time_outlined),
              onTap: _choisirHeure,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _enEnvoi ? null : _valider,
              style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
              child: _enEnvoi
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Ajouter le rappel'),
            ),
          ],
        ),
      ),
    );
  }
}
